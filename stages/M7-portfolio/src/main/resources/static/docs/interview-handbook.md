# 面试问答手册（基于 M1–M7 真实实现）

> 用法：这是「被追问时怎么答」的速查手册，不是背诵稿。每题按 **考点 → 参考回答 → 追问方向** 组织。
> 所有答案锚定本仓库 `stages/M7-portfolio/`（以 M5 为基线的最终作品集）真实代码与设计，能落到类名/参数/公式才算掌握。
> 配套：[`platform-compare.md`](./platform-compare.md)（选型与 TCO）、[`enterprise-migration.md`](./enterprise-migration.md)（企业平移）、[`production-readiness.md`](./production-readiness.md)（生产兜底）。

---

## L1 能跑通 / 能写码（面试官不会直接问，但会默认你会）

### Q1 你的项目整体架构是什么？
**考点**：能否一句话说清分层。
**答**：Spring Boot 3 + Spring AI 的自研 RAG/Agent 作品集，7 个物理独立的 stage：M1 环境 → M2 基础 RAG → M3 检索管道 → M4 Agent → M5 工程化与评估（含 LLM Wiki）→ M6 平台对比 → M7 统一门户。核心链路：`corpus/ → 解析/切片 → Qdrant(稠密)+本地 BM25(稀疏) → RRF 融合 → Rerank → 生成带引用答案`，Agent 在其上做自主 ReAct，旁路挂语义缓存、成本看板、双 RAGAS、Micrometer 可观测。
**追问**：各 stage 为什么物理独立？——逻辑递进、零依赖、可单独部署，便于逐阶段讲解与回滚。

### Q2 一条问答请求从进来到返回，经过哪些类？
**答**：
- 普通问答：`ApiController.ask → PipelineService.run →（QueryRewriter → HybridSearcher → Reranker → AnswerService）→ PipelineResult`。
- Agent 问答：`AgentController → AgentOrchestrator.run / runStream → ToolRegistry（knowledgeSearch/codeSnippetSearch）→ CostMeter 计成本 → AgentResult`。
- SSE 流式：`runStream` 后台线程驱动，`AgentEventSink.emitStep/emitToken` 推 `event:step` / `event:token`。

---

## L2 能讲清原理（必考，要能回答"为什么"）

### Q3 为什么用混合检索？稠密和稀疏各自解决什么？
**考点**：两种召回的互补性。
**答**：稠密（Qdrant 向量）抓**语义相似**，"循环依赖"能召回讲"循环引用"的段落，但对精确词（类名、错误码、API 名）弱；稀疏（本地 `Bm25Index`）抓**词面精确匹配**，正好补这个短板。中文分词用单字 + 相邻二字 bigram，零外部依赖。两路同批切片入同源，才能融合。
**追问**：只用一种会怎样？——纯稠密漏精确词，纯稀疏漏同义改写；混合是召回率的保底。

### Q4 为什么用 RRF 而不是加权求和？公式是什么？
**考点**：量纲无关的融合。
**答**：`score(d) = Σ 1/(k + rank_i(d))`，`k=60`（`rag.rrf-k`）。稠密是余弦相似度（0–1），BM25 是词频得分（可大于 1），**量纲不同无法直接加权**；RRF 只用名次，天然适配。同一 docId 在两路命中会累加分数——这正好让"两路都认为相关"的片段排更前。
**源码**：`HybridSearcher.search()` 中 `fusedScore.merge(docId, 1.0/(k+rank), Double::sum)`。
**追问**：k 调大调小的影响？——k 越大越压低低名次贡献，融合更依赖头部；k 小则尾部也有机会。

### Q5 为什么 Rerank 只做前 N 条？N 怎么定？
**考点**：成本与收益的平衡。
**答**：`PipelineService` 取融合后 `rerankTopN=10` 条送百炼 `qwen3.7-text-rerank`，因为 Rerank 是按文档数计费的调用，全量重排成本高、收益递减。前 10 条已覆盖绝大多数相关片段。重排失败（网络/鉴权/响应异常）降级为融合顺序，链路不中断（`Reranker.rerank()` 的 catch）。
**追问**：为什么 RRF 之后还要 Rerank？——RRF 是粗粒度名次融合，Rerank 用 cross-encoder 级模型做 query-doc 精排，精度更高。

### Q6 Query 改写做了什么？关掉会怎样？
**答**：`QueryRewriter` 用 LLM 把口语化/指代不清的问题改写成更适合检索的查询（`rag.query-rewrite-enabled=true`）。关掉则直接用原问题，召回率下降但省一次 LLM 调用。改写失败/空结果时降级用原问题（`PipelineService` 中 `retrievalQuery` 兜底）。

### Q7 语义缓存怎么判定命中？为什么只缓存"含引用"的结果？
**考点**：缓存正确性与命中策略。
**答**：`SemanticCache.get()` 对问题做 embedding，遍历缓存项算余弦相似度，`≥0.92`（`rag.cache.similarity-threshold`）即命中，回放完整 `AgentResult`（轨迹+答案）。`put()` 时**只缓存 finalAnswer 非空且 citations 非空**的结果——无引用可能是幻觉或空检索，缓存它等于把错误固化。Caffeine 有界 200 条、access 后 30 分钟过期，命中/未命中各有 Micrometer Counter。
**追问**：相似度阈值怎么定？——太低会把不同问题误命中（答非所问），太高命中率过低；0.92 是实测折中，应结合误命中率调。

### Q8 为什么缓存命中要回放"轨迹"而不只是答案？
**答**：前端时间线展示的是 `AgentStep` 序列（THOUGHT/ACTION/OBSERVATION/FINAL）。若命中只回答案、不回放轨迹，用户体验会"闪烁"——同样的问题一次有完整推理过程、一次直接出答案。回放完整 `AgentResult` 保证呈现一致，也便于审计。

### Q9 切片策略是什么？为什么有 overlap？
**答**：`MarkdownSectionParser` 按标题分节，`TextChunker` 按 `max-chars=800`、`overlap=120` 切片。overlap 防止答案横跨切片边界时被切断——相邻片重叠 120 字符，保证跨界的句子至少在一个完整片段里。切片 ID 用 `相对路径#标题#序号` 的 nameUUID 确定性生成，重复入库幂等。

### Q10 为什么顶层 Wiki 分类直接复用 corpus 子目录？
**答**：`corpus/{spring,database,distributed,business-scenarios}` 天然是知识分类，复用它做 Wiki 页面树（`KnowledgeGraph.tree()` 取来源首段目录）可避免再维护一套分类体系，且语料与页面结构同步演进。

---

## L3 能做选型权衡（M6 素材要能脱口而出）

### Q11 为什么不直接用 Dify / 百炼知识库，要自研？
**考点**：选型叙事，边界感。
**答**：不互斥，是分层：百炼/Dify 是平台层（模型 + 托管知识库 + 可视化编排），自研是应用层。平台的硬边界是**百炼 RAG 不支持替换底层检索/生成组件**；自研能代码级控制每一层，且平台不强调的能力（语义缓存、双 RAGAS、LLM Wiki 知识演进）恰是我的差异化。面试话术：快速上线选平台，需可控/差异化选自研，实践中推荐"托管模型 + 自研应用"。
**追问**：什么规模下该改用平台？——团队缺检索工程力、场景标准、合规可接受公有云时。

### Q12 Qdrant 和 Milvus 你怎么选？
**答**：都是向量库，可平滑替换（项目面向 Spring AI `VectorStore` 接口）。Qdrant 轻量、本地 Docker 一键、中小规模够用；Milvus 分布式、十亿级、集群治理强。学习期用 Qdrant，企业大规模或需要精细调参时换 Milvus。TCO 上 Milvus 有集群运维成本，需按规模权衡。

### Q13 TCO 要考虑哪几项？
**答**：五项——① 模型调用费（token×单价）② 向量集群/存储费 ③ 运维人力 ④ 合规改造 ⑤ 扩容弹性。学习期近乎零成本（本地 Qdrant + 按量百炼），企业要能按规模算清这五项。

### Q14 你的模型层为什么这样搭？
**答**：**embedding 走百炼原生 DashScope API**（`qwen3.7-text-embedding-flash`，已验证网关根地址原生端点可用），**chat 走百炼 OpenAI 兼容端点**（工作空间模型 `qwen3.8-27b` 只在兼容端点可用，原生接口不认），**rerank 走百炼原生 rerank 接口**（`qwen3.7-text-rerank`）。这是被工作空间能力边界倒逼出的组合，不是随意选。

### Q15 成本看板怎么算钱？数据准吗？
**答**：`CostMeter.record()` 从 `ChatResponse.metadata.usage` 取 prompt/completion token，按 `input=0.004 / output=0.012 元/1k` 累计（`rag.cost.*` 可配），保留最近 50 条明细，`/api/metrics/cost` 出 JSON。**这是估算**，单价是 qwen 近似值、embedding 用量部分靠估算；真实账单以厂商为准。iveness 亮点是"按 stage 拆分"（rewrite/retrieve/rerank/generate/eval/wiki-extract），能定位钱花在哪一环。

---

## L4 能扛生产问题（最大缺口，用 production-readiness.md 补）

### Q16 模型调用超时 / 限流怎么办？
**答**：当前学习版未做，但方案明确：给 ChatClient 调用加超时 + 有限重试（指数退避 + 抖动），重试仍失败则降级——RAG 问答退化为"仅检索片段 + 提示"，Agent 退化为强制一次真实检索后作答。限流用令牌桶 + 队列，配合多模型 fallback。详见 `production-readiness.md` 第 2 节。
**注意**：诚实说"我做的是学习版，但清楚企业级缺什么"。

### Q17 Qdrant 挂了，问答还能用吗？
**答**：当前 `HybridSearcher` 对稠密检索的 RuntimeException 做了 try-catch，降级为空，稀疏 BM25 仍可兜底返回——所以**部分可用**（ loses 语义召回）。这是已实现的降级。企业级还要加：向量库健康检查、熔断、缓存兜底、告警。

### Q18 多租户 / 文档级权限怎么设计？
**答**：当前未实现。方案：语料入库时打 `tenantId`/`acl` 元数据，检索时在 `SearchRequest` 加 filter（Qdrant payload filter），生成时引用也受权限约束，避免"答案泄露无权文档"。参见 `production-readiness.md` 第 3 节。

### Q19 用户投诉"答案不准"，怎么排查？
**答**：按链路五步定位（SOP 见 `production-readiness.md` 第 6 节）：① 看引用溯源——引用是否指向正确文档；② 看检索召回——`PipelineResult.dense/sparse/fused` 里有没有正确片段；③ 看 Rerank 分数——正确片段是否被排到后面；④ 看 Query 改写——改写是否偏离原意；⑤ 看语料质量——原文是否就有错/过期。定位后用双 RAGAS 的 context_relevancy / faithfulness 量化是哪一环掉分。

### Q20 语义缓存会不会导致"答案过期"？
**答**：会——语料更新后缓存里的旧答案仍可能命中。当前靠 30 分钟 TTL 缓解。企业级方案：入库/文档更新时按 source 前缀主动失效相关缓存，或给缓存项打语料版本号。

---

## L5 能做架构决策（15 年经验面试官关注）

### Q21 让你给团队设计一套企业知识助手，怎么分阶段落地？
**答**：四阶段——① MVP：托管模型 + 基础 RAG 跑通，验证价值；② 增强：混合检索 + Rerank + 引用溯源，用 RAGAS 建立基线；③ 工程化：流式/缓存/成本/可观测，上质量门禁；④ 企业级：多租户/权限/私有化/高可用/合规。每阶段有可量化验收指标（召回率、faithfulness、P95 延迟、单次成本）。

### Q22 这个项目最大的技术决策是什么？为什么？
**答**：**手动 ReAct + 结构性护栏**，而非 Spring AI 自动工具调用。原因：① 能把每轮 THOUGHT/ACTION/OBSERVATION 逐条落进 `AgentStep` 供前端完整可视化；② 对 OpenAI 兼容端点的工具调用兼容性更可控；③ 关键——`internalToolExecutionEnabled(false)` 让 tool_calls 原样透出，配合"模型未调工具就强制一次真实检索"的护栏，杜绝"幻觉式谎称已调用工具"。

### Q23 你踩过最深的坑是什么？
**答**（选一个讲透）：百炼 OpenAI 兼容端点的 chat 模型在工作空间里只暴露在 `/compatible-mode`，原生 DashScope 接口不认；且 base-url 只能写到 `/compatible-mode`（Spring AI 会自己拼 `/v1/chat/completions`，写成 `/compatible-mode/v1` 会 404）。这是反编译确认后解决的。另一个是"末轮重流式不稳定且双倍 token"，改为对真实答案按 4 字符分片推送——内容 100% 来自模型，只做呈现拆分。

### Q24 你怎么向非技术方解释这个项目的价值？
**答**："让散落在文档里的知识可被准确问答、每条答案带出处、复杂问题能自动拆解，并且能持续沉淀成可演进的知识库（Wiki），而不是一次性检索。"配合门户页（`stages/M7-portfolio/` 的 `/`）现场演示最有说服力。

---

## 速记：高频追问 40 题索引

| # | 问题 | 层级 |
|---|------|------|
| 25 | 解析/切片怎么保证幂等？ | L2 |
| 26 | BM25 中文分词怎么做？ | L2 |
| 27 | RRF 同 docId 命中两路为什么会加分？ | L2 |
| 28 | Rerank 失败如何降级？ | L2 |
| 29 | Query 改写失败怎么办？ | L2 |
| 30 | 缓存命中为什么不计成本？ | L2 |
| 31 | 双 RAGAS 各评什么？ | L3 |
| 32 | faithfulness 和 answer_relevancy 区别？ | L3 |
| 33 | 为什么要有 LLM Wiki 而不只是 RAG？ | L3 |
| 34 | Wiki 增量修订的 merge 策略？ | L3 |
| 35 | 图谱为什么用本地 JSON 不用 Neo4j？ | L3 |
| 36 | SSE 为什么分片而不是真流式？ | L3 |
| 37 | Micrometer 埋了哪些指标？ | L3 |
| 38 | Agent 最大步数为什么是 6？ | L3 |
| 39 | 引用为什么按 source+heading 去重？ | L2 |
| 40 | Dify 的强项和你的强项分别是什么？ | L3 |

> 以上 25–40 的答案都能在本文对应主题或 `stages/M7-portfolio/README.md` 找到。答题原则：**先给结论 → 再给代码/参数佐证 → 最后讲边界与取舍**。

---

## 答题通用心法

1. **不背结论，背依据**：说相似度阈值 0.92，就要能讲"太低误命中、太高低命中"的权衡。
2. **有数字就赢**：`topK=6`、`rerankTopN=10`、`k=60`、`overlap=120`、单价 0.004/0.012——这些参数让回答可信。
3. **诚实边界**：主动说"学习版没做多租户，但我知道怎么加"，比硬吹更得分。
4. **五段式讲金点**：场景 → 问题 → 方案 → 数据 → 取舍。推荐深挖：结构性护栏、双 RAGAS、LLM Wiki 增量修订、语义缓存。
