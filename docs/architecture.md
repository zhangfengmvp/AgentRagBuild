# 架构总览

> 一句话结论：本项目把 RAG、Agent、Wiki、Eval 和 Cost 收拢到一条可观测的 Java/Spring 工程链路中。

- 适合读者：想理解项目全貌的人
- 前置阅读：[getting-started.md](getting-started.md)
- 对应代码：`stages/M5-engineering`、`stages/M7-portfolio`
- 状态：已完成

---

## 1. 端到端架构

```mermaid
flowchart LR
    U[用户 / 门户] --> API[Spring Boot API]

    subgraph RAG[RAG 链路]
        RW[Query 改写] --> HR[混合检索<br/>Dense + BM25]
        HR --> RR[RRF 融合]
        RR --> RG[Rerank]
        RG --> GEN[生成 + 引用]
    end

    subgraph AGENT[Agent 链路]
        ORCH[AgentOrchestrator] --> TOOL[Tool 抽象]
        TOOL --> GR[真实检索兜底]
        TOOL --> WF[Wiki 工具]
        ORCH --> TRACE[轨迹事件]
    end

    subgraph DATA[数据与知识]
        Q[(Qdrant)]
        KG[(wiki/kg.json)]
        C[(corpus/)]
    end

    subgraph GOV[治理层]
        COST[CostMeter]
        EVAL[LLMJudgeService]
        METRIC[Micrometer]
        CACHE[SemanticCache]
    end

    API --> RAG
    API --> AGENT
    HR --> Q
    WF --> KG
    C --> Q
    GEN --> CACHE
    ORCH --> COST
    GEN --> COST
    ORCH --> EVAL
    RAG --> METRIC
    AGENT --> METRIC
```

---

## 2. 四条主链路

### 2.1 增强问答链

```text
用户问题
  -> Query 改写
  -> Qdrant 稠密检索 + 本地 BM25 稀疏检索
  -> RRF 融合
  -> Rerank 精排
  -> 生成带引用答案
```

核心代码锚点：

```text
HybridSearcher.search()
Reranker.rerank()
PipelineService.run()
```

---

### 2.2 Agent 链

```text
用户问题
  -> AgentOrchestrator 手动 ReAct
  -> THOUGHT / ACTION / OBSERVATION / FINAL
  -> Tool 抽象调用真实检索或 Wiki
  -> 结构性护栏
  -> 最终答案 + 轨迹
```

核心设计：

```text
internalToolExecutionEnabled(false)
agentMaxSteps = 6
模型谎称调用工具时，强制一次真实检索兜底
```

---

### 2.3 Wiki 链

```text
corpus/ 文档
  -> LLM 抽取实体与关系
  -> KnowledgeGraph merge / version / source append
  -> wiki/kg.json 持久化
  -> /wiki 浏览式页面
```

Wiki 与扁平 RAG 的区别：

```text
RAG 回答“相关片段是什么”
Wiki 维护“实体之间如何关联、如何随新资料演进”
```

---

### 2.4 治理链

| 能力 | 实现 | 入口 |
|---|---|---|
| 成本 | `CostMeter` 按阶段累计 token × 单价 | `/api/metrics/cost` |
| 评估 | Java LLM Judge + Python 真 RAGAS | `/api/eval/recent` |
| 缓存 | 语义相似度阈值 0.92，仅缓存带引用答案 | `SemanticCache` |
| 指标 | Micrometer 计时 / 计数 | `/actuator/prometheus` |
| 流式 | SSE step / token / meta / done 事件 | `/api/agent/stream` |

---

## 3. 工程原则

| 原则 | 在本项目里的体现 |
|---|---|
| 逻辑递进、物理独立 | M1–M7 都是独立 Spring Boot 子项目 |
| 架构与语料解耦 | 换 `corpus/` 即可平移到企业知识库 |
| 模型层可替换 | Spring AI 接百炼；LangChain4j 作对照 |
| 不确定性可观测 | ReAct 轨迹、SSE 事件、评估记录 |
| 成本可量化 | 阶段化 token 统计与缓存命中计数 |
| 企业可平移 | 本地组件逐项映射到托管服务 / K8s / 网关 / APM |

---

## 4. 企业替换边界

| 本地实现 | 企业替代 |
|---|---|
| Qdrant Docker | 托管向量库 / Milvus / pgvector |
| 百炼 API Key | 模型网关 + Secret Manager |
| Caffeine 语义缓存 | Redis / 分布式缓存 |
| `wiki/kg.json` | 图数据库 / 知识图谱服务 |
| Micrometer 本地端点 | OTel + Prometheus + Grafana / ARMS |
| 手写 Tool 抽象 | MCP Server / 企业内部工具注册中心 |
| 单实例 Spring Boot | K8s + HPA + 灰度发布 |
| 文件语料 | 文档系统 / 数据湖 / OSS |

详细版见 [enterprise-migration.md](enterprise-migration.md) 与 [production-readiness.md](production-readiness.md)。

---

## 5. 后续演进

4 周深化计划会在这张架构图上新增：

```text
M8：业务 Tool Calling 与结构化输出
M9：StateGraph / Checkpoint / Human-in-the-loop
M10：MCP Server / Client
M11：Eval Harness / Guardrail / Cost 治理增强
```

路线见 [../LEARNING-PLAN.md](../LEARNING-PLAN.md)。
