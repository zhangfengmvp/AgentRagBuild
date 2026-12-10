# 决策：Java First，Python 辅助

> 一句话结论：本项目的在线服务和实战代码以 Java / Spring 为主线，Python 只用于阅读教程示例和运行少量评估脚本。

- 状态：已采纳
- 相关文档：[4 周总览](../learning/week-0-overview.md)、[学习计划](../../LEARNING-PLAN.md)

---

## 1. 背景

学习者背景：

```text
Java 基础扎实，长期做业务系统；
Python 基础薄弱；
目标是业务系统 Agent 开发，不做模型训练。
```

Agent 学习资料现状：

```text
LangChain / LangGraph / Hello-Agents 等资料 Python 优先；
但企业存量业务系统大量使用 Java；
生产落地更关心权限、事务、并发、可观测、审计和回滚。
```

---

## 2. 可选方案

| 方案 | 优点 | 代价 |
|---|---|---|
| A. Python 主线 | 教程最多、框架最新、复现最快 | 与现有 Java 能力断层，生产化优势难发挥 |
| B. Java 主线 | 贴合业务系统，复用 Spring 工程能力 | 前沿示例需要翻译，社区问答密度较低 |
| C. 双栈平均用力 | 两边都懂一点 | 时间分散，两边都难以形成作品级证据 |

---

## 3. 决策

```text
选择 B：Java 主线，Python 辅助。
```

具体分工：

| 能力 | 语言 |
|---|---|
| 在线 Agent 服务 | Java / Spring |
| Tool Calling | Java |
| State / Checkpoint | Java |
| MCP Server / Client | Java |
| Eval 业务断言 | Java |
| RAGAS 离线评估 | Python，可选 |
| 开源教程阅读 | Python 示例当作伪代码读 |

---

## 4. 理由

### 4.1 Java 能力可直接迁移

业务 Agent 的难点不在模型调用，而在：

```text
权限
幂等
超时
重试
事务
审计
降级
成本
回滚
可观测
```

这些都是 Java 后端工程师的存量优势。

### 4.2 Java 生态已经够用

本项目主线使用：

```text
Spring AI：模型调用、工具调用、Advisor、MCP
LangChain4j：AI Services、@Tool、RAG 管道对照
LangGraph4j / Spring AI Alibaba Graph：状态编排参考
MCP Java SDK：业务系统工具协议
```

### 4.3 Python 只需达到“可读可跑”

目标不是写 Python 服务，而是：

```text
能读懂 LangChain / LangGraph 示例
能跑一个评测脚本
能改 prompt 和参数
能把 Python 概念翻译成 Java 实现
```

---

## 5. 代价

| 代价 | 应对方式 |
|---|---|
| 前沿资料多为 Python | 用 `llm-master` / hello-agents 读概念，不逐行复现 |
| Java 社区问答少 | 优先看官方文档、源码、测试用例 |
| 高层 Agent 抽象演进慢 | 手写状态机与 Tool 抽象，保证可控 |
| 需要版本纪律 | 锁定 Spring AI / LangChain4j 版本，不追最新 beta |

---

## 6. 验证方式

本决策已由 M1–M7 初步验证：

```text
M2–M3：Java 完成 RAG 全链路
M4：Java 手写 ReAct 与工具护栏
M5：SSE、缓存、成本、Micrometer、Wiki、评估
M7：统一门户与企业平移说明
```

后续由 M8–M11 继续验证：

```text
业务 Tool Calling
StateGraph / Checkpoint
MCP Java
Eval / Cost 治理
```

---

## 7. 重新评估条件

如果出现以下情况，需要重新评估：

```text
1. 团队明确选择 Python 作为在线 Agent 主栈；
2. 核心依赖只剩 Python SDK，Java 无可用替代；
3. 业务需要大量论文复现或训练侧协作；
4. Java 框架出现长期停更或企业级能力缺失。
```

在此之前，不因为“Agent 圈子都用 Python”而切换主线。
