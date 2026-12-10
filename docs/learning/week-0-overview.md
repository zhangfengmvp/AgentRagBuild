# Week 0：4 周 Agent 深化总览

> 一句话结论：这 4 周不是“看更多框架”，而是在现有 Java/Spring 项目上交付一个可运行、可评估、可复盘、能讲清楚生产取舍的业务型 Agent。

- 适合读者：Java 后端工程师、本项目的继续学习者
- 前置阅读：[文档总导航](../README.md)、[学习计划](../../LEARNING-PLAN.md)
- 阅读时间：15–20 分钟
- 状态：骨架

---

## 0. 目标定义

4 周后希望达到的不是“学完 Agent”，而是三件可验证的事：

```text
1. 深刻理解：能说清 Agent / Workflow / Tool / State / MCP / Eval 的边界与取舍。
2. 实际落地：有一个本地可运行、可演示、可追踪的业务 Agent。
3. 解决过问题：至少有 5 个真实问题被记录、修复并验证。
```

对应表达：

```text
我不只是调用了模型 API，而是把一个非确定性组件接入业务系统，
并用工程手段把权限、状态、失败恢复、成本、评测和审计重新强制起来。
```

---

## 1. 约束与原则

| 原则 | 含义 |
|---|---|
| Java 主线 | 在线服务和实战代码全部用 Java / Spring |
| Python 辅助 | 只读教程示例、评测脚本，不做 Python 服务 |
| 不碰模型训练 | 不做预训练、微调、Transformer 手撕 |
| 单主线项目 | 4 周只做一个企业工单 Agent，持续演进 |
| 证据驱动 | 每个阶段都有代码、文档、评测、问题记录 |
| 本地可实现 | 所有能力先给出本地可运行方案 |
| 生产可替换 | 每个本地组件都写清企业级替代方案 |

决策依据见 [why-java-first.md](../decisions/why-java-first.md)。

---

## 2. 主线项目：企业工单 Agent

示例任务：

```text
帮我查一下订单 ORD-10001 为什么还没发货。
如果能退款，先预览退款方案，需要我确认后再执行。
```

工具集：

| 工具 | 类型 | 说明 |
|---|---|---|
| `queryOrder` | 只读 | 查询订单状态 |
| `queryLogistics` | 只读 | 查询物流轨迹 |
| `queryRefundPolicy` | 只读 / RAG | 查询退款规则并给引用 |
| `previewRefund` | 预览 | 生成退款方案，不执行 |
| `executeRefund` | 高危写入 | 必须人工确认 |
| `notifyUser` | 外部动作 | 必须审计 |

---

## 3. 四周计划

| 周次 | 主题 | 核心交付 | 文档资产 |
|---|---|---|---|
| Week 1 | 工具调用与结构化输出 | Tool Calling、参数校验、高危确认 | `week-1-tool-calling.md`、`labs/tool-calling.md` |
| Week 2 | 状态编排与失败恢复 | State、Checkpoint、条件边、重试上限 | `week-2-stategraph.md`、`labs/state-and-checkpoint.md` |
| Week 3 | MCP 与业务集成 | MCP Server / Client、权限矩阵、审计 | `week-3-mcp.md`、`labs/mcp-integration.md` |
| Week 4 | Eval / Cost / 生产替代 | 50 条评测集、Trace、成本、生产映射 | `week-4-eval-production.md`、`eval-report.md` |

---

## 4. 每周四件套

每周都必须留下这四类资产：

```text
1. 代码：一个可运行能力
2. 文档：一篇 week-x 总结
3. 问题：一张 incident card
4. 证据：一份评测或验证结果
```

示例：

```text
Week 1
代码：stages/M8-business-agent 工具调用主链路
文档：docs/learning/week-1-tool-calling.md
问题：docs/incident-cards/001-wrong-tool-selection.md
证据：docs/eval/eval-report.md 中的工具选择正确率
```

---

## 5. 完成定义

### 5.1 深刻理解的自测

- [ ] 能画出 RAG + Agent + Eval 端到端架构
- [ ] 能解释 Agent 与 Workflow 的边界
- [ ] 能解释 Function Calling 与 MCP 的区别
- [ ] 能解释 State / Checkpoint / Human-in-the-loop 的作用
- [ ] 能解释为什么 Agent 必须评估“过程”而不只是“答案”

### 5.2 实际落地的自测

- [ ] 本地能启动业务 Agent
- [ ] 至少 6 个工具可调用
- [ ] 高危工具有人工确认
- [ ] 工具失败能恢复或正确失败
- [ ] 有完整 Trace
- [ ] 有成本统计

### 5.3 解决问题的自测

- [ ] 至少 5 张 incident card
- [ ] 每张都有“现象 → 根因 → 修复 → 验证”
- [ ] 至少有一个优化前后指标对比

---

## 6. 与 M1–M7 的关系

M1–M7 已经完成：

```text
M1 环境
M2 基础 RAG
M3 RAG 管道
M4 Agent
M5 工程化与 Wiki
M6 平台对比
M7 作品集
```

M8–M11 是在 M7 基础上的业务深化：

```text
M8 业务工具调用
M9 状态编排与恢复
M10 MCP 集成
M11 Eval / Trace / Cost 治理
```

它们仍然保持独立子项目、独立 README、独立可运行的风格。

---

## 7. 下一步

- 看 [文档总导航](../README.md)
- 看 [写作规范](../STYLE-GUIDE.md)
- 看 [评测集模板](../eval/eval-set.md)
- 看 [问题卡片模板](../incident-cards/README.md)
