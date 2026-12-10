# 文档写作规范

> 目标：让别人读这个仓库时，始终知道自己在哪里、为什么读、读完能得到什么。
> 清晰不是信息少，而是信息有层级；愉悦不是排版花，而是读者不用猜。

本规范适用于 `docs/` 下所有长期文档，也适用于新增阶段的 `README.md`。

---

## 1. 每篇文档的固定开头

每篇文章开头必须使用一句话说明价值：

```md
> 一句话结论：这篇文章解决什么问题。
```

然后尽快回答四个问题：

```text
适合谁读
前置条件是什么
大约需要多久
读完后能得到什么
```

推荐开头模板：

```md
# 标题

> 一句话结论：本文说明 X 如何在本项目里落地，以及它解决什么问题。

- 适合读者：...
- 前置阅读：...
- 阅读时间：...
- 对应代码：...
```

---

## 2. 标准章节模板

学习类文档推荐结构：

```md
# 标题

> 一句话结论。

## 0. 这篇文档适合谁
## 1. 背景：为什么需要它
## 2. 核心概念：先用图讲清楚
## 3. 我如何实现的
## 4. 遇到的真实问题
## 5. 修复方案
## 6. 验证结果
## 7. 企业级替代方案
## 8. 面试怎么讲
## 9. 延伸阅读
```

如果文章较短，可以合并第 4–6 节，但不要省略“问题”和“验证”。

---

## 3. 十条写作规则

1. **结论先行**：先给结论，再给背景。
2. **一页一主题**：一篇文档只解决一个核心问题。
3. **段落不超过 4 行**：超过就拆成列表或小标题。
4. **先图后码**：机制类内容先给 Mermaid 图，再给关键代码。
5. **表格用于对比**：选型、差异、指标、状态优先用表格。
6. **代码块必须可执行或可复制**：写清命令、路径、预期结果。
7. **技术判断必须带取舍**：说明为什么选 A，不选 B，代价是什么。
8. **“我解决了问题”必须写证据**：现象 → 根因 → 修复 → 验证数据。
9. **面试表达单独成节**：避免把口语化表达混入技术说明。
10. **不写空泛评价**：少写“很优雅、很强大”，多写“解决了什么、代价是什么”。

---

## 4. 图示规范

优先使用 GitHub 原生 Mermaid，减少图片维护成本。

### 架构图

```mermaid
flowchart LR
    A[用户输入] --> B[API 入口]
    B --> C[编排层]
    C --> D[检索层]
    C --> E[工具层]
    D --> F[向量库]
    E --> G[业务系统]
    C --> H[生成层]
    H --> I[答案 + 引用]
```

### 时序图

适合解释 ReAct、工具调用、人工确认：

```mermaid
sequenceDiagram
    participant U as 用户
    participant A as Agent
    participant T as Tool
    U->>A: 查询订单状态
    A->>T: queryOrder(orderId)
    T-->>A: 订单结果
    A-->>U: 带证据的回答
```

### 状态图

适合解释 Checkpoint、Human-in-the-loop：

```mermaid
stateDiagram-v2
    [*] --> Understand
    Understand --> Retrieve
    Retrieve --> Decide
    Decide --> Confirm: 高风险动作
    Confirm --> Execute: 用户确认
    Execute --> Answer
    Decide --> Answer: 只读回答
```

---

## 5. 代码块规范

每个代码块都要满足：

```text
1. 有语言标记：bash / java / yaml / json / python
2. 有上下文：从哪个目录执行
3. 有预期结果：输出什么或访问哪个地址
4. 不出现真实密钥
```

示例：

```bash
cd stages/M7-portfolio
export DASHSCOPE_API_KEY=你的百炼Key
mvn spring-boot:run
```

密钥示例只能写：

```text
sk-xxxx
```

---

## 6. 命名规范

| 类型 | 命名 |
|---|---|
| 周报 | `docs/learning/week-{n}-{topic}.md` |
| Lab | `docs/labs/{topic}.md` |
| 决策记录 | `docs/decisions/{decision-name}.md` |
| 问题卡片 | `docs/incident-cards/{编号}-{problem}.md` |
| 评测资产 | `docs/eval/{asset}.md` 或 `.csv` |
| 截图 | `evidence/screenshots/{编号}-{topic}.png` |
| Trace | `evidence/traces/{编号}-{topic}.json` |

编号统一使用三位数，例如：

```text
001-wrong-tool-selection.md
002-missing-tool-args.md
```

---

## 7. 状态标记

文档标题下或表格中可以使用状态标记：

```text
已完成 / 骨架 / 待创建 / 需复核
```

不要使用含义不清的标记，例如“done”、“TODO”。

---

## 8. 提交前检查清单

提交文档前逐项确认：

- [ ] 开头有一句话结论
- [ ] 说明了适合谁读和前置条件
- [ ] 有图表或表格帮助理解
- [ ] 所有相对链接可点击
- [ ] 所有代码块有语言标记
- [ ] 没有真实 API Key
- [ ] 有“取舍”或“企业级替代方案”
- [ ] 涉及问题时有验证结果
- [ ] 已按需要执行 `./scripts/sync-docs.sh`
