# 文档导航

> AgentRagBuild 的文档总入口。长期文档以 `docs/` 为唯一事实源；M7 门户里的静态文档由 `scripts/sync-docs.sh` 从这里同步，避免双写漂移。

本项目不是一组彼此独立的 Demo，而是一条从 **Java 基础能力** 走向 **业务系统 Agent 工程落地** 的学习路径。文档按“阅读、实现、验证、复盘、面试、生产化”六类组织。

---

## 1. 按时间选择阅读路径

| 可用时间 | 建议路径 | 你会得到什么 |
|---|---|---|
| 3 分钟 | [项目 README](../README.md) | 项目定位、能力矩阵、快速开始入口 |
| 10 分钟 | [5 分钟跑起来](getting-started.md) → [架构总览](architecture.md) | 能跑通 M7，并理解端到端链路 |
| 30 分钟 | [4 周学习总览](learning/week-0-overview.md) → [学习路线](../LEARNING-PLAN.md) | 理解 M1–M7 与后续 M8–M11 的关系 |
| 半天以上 | 按下方“文档地图”系统阅读 | 能复现、能讲解、能迁移到企业场景 |

---

## 2. 文档地图

### 2.1 入门与架构

| 文档 | 作用 |
|---|---|
| [getting-started.md](getting-started.md) | 本地启动、环境变量、首次入库、核心接口冒烟 |
| [architecture.md](architecture.md) | RAG + Agent + Wiki + Eval/Cost 的端到端架构图 |
| [../PROJECT-MEMO.md](../PROJECT-MEMO.md) | 可携带的项目快照，适合换会话或换人时快速同步 |

### 2.2 4 周 Agent 深化计划

| 文档 | 对应阶段 |
|---|---|
| [week-0-overview.md](learning/week-0-overview.md) | 目标、原则、能力边界、交付标准 |
| Week 1：工具调用与结构化输出 | 待创建，对应 M8 |
| Week 2：状态编排与失败恢复 | 待创建，对应 M9 |
| Week 3：MCP 与业务系统集成 | 待创建，对应 M10 |
| Week 4：Eval / Trace / Cost / 生产替代 | 待创建，对应 M11 |
| [../LEARNING-PLAN.md](../LEARNING-PLAN.md) | M1–M11 总路线 |

### 2.3 实验说明

| 文档 | 作用 |
|---|---|
| [labs/README.md](labs/README.md) | Lab 系列索引与统一模板 |
| [tool-calling.md](labs/tool-calling.md) | 待 Week 1 创建：工具契约、参数校验、高危工具确认 |
| [state-and-checkpoint.md](labs/state-and-checkpoint.md) | 待 Week 2 创建：状态机、Checkpoint、失败恢复 |
| [mcp-integration.md](labs/mcp-integration.md) | 待 Week 3 创建：MCP Server / Client、权限边界 |
| [eval-harness.md](labs/eval-harness.md) | 待 Week 4 创建：评测集、轨迹断言、指标报告 |

### 2.4 技术决策记录

| 文档 | 作用 |
|---|---|
| [why-java-first.md](decisions/why-java-first.md) | 为什么 Java 是主线，Python 只作辅助 |
| workflow-vs-agent.md | 待创建：什么时候不需要 Agent |
| self-built-vs-framework.md | 待创建：手写编排与框架编排的取舍 |
| local-vs-production.md | 待创建：本地 Demo 与生产系统的替换边界 |

### 2.5 证据与复盘

| 文档 | 作用 |
|---|---|
| [eval-set.md](eval/eval-set.md) | 50 条评测任务的定义模板 |
| [incident-cards/README.md](incident-cards/README.md) | “解决过什么问题”的索引与模板 |
| [../evidence/curl-examples.md](../evidence/curl-examples.md) | 可直接复制的请求示例 |
| [../evidence/README.md](../evidence/README.md) | 截图、Trace、请求证据的组织规则 |

### 2.6 面试与生产化

| 文档 | 作用 |
|---|---|
| [interview-handbook.md](interview-handbook.md) | L1–L5 分层面试问答手册 |
| [production-readiness.md](production-readiness.md) | 企业级兜底方案与六大缺口 |
| [enterprise-migration.md](enterprise-migration.md) | 架构与语料解耦，企业平移说明 |
| [platform-compare.md](platform-compare.md) | 自研方案与百炼 / Dify / RAGFlow / Milvus 对比 |

---

## 3. 文档状态约定

| 标记 | 含义 |
|---|---|
| `已完成` | 内容可阅读，且锚定真实代码或真实运行结果 |
| `骨架` | 结构已建立，等待对应阶段填充 |
| `待创建` | 已列入计划，尚未创建 |
| `需复核` | 内容依赖外部版本或文档，使用前需确认 |

当前状态：

```text
M1–M7：已完成
M8–M11：骨架阶段，随 4 周计划逐周填充
```

---

## 4. 维护规则

1. `docs/` 是长期文档的唯一事实源。
2. 不要直接修改 `stages/M7-portfolio/src/main/resources/static/docs/` 下的副本。
3. 修改公开文档后，执行：

   ```bash
   ./scripts/sync-docs.sh
   ```

4. 每篇新文档先按 [STYLE-GUIDE.md](STYLE-GUIDE.md) 的结构写，再逐步补充细节。
5. 每周学习结束后，至少新增或更新：

   ```text
   一篇 week-x 文档
   一张 incident card
   一个评测或验证结果
   ```

---

## 5. 返回入口

- [项目 README](../README.md)
- [学习计划](../LEARNING-PLAN.md)
- [项目快照](../PROJECT-MEMO.md)
