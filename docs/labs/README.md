# Lab 系列索引

> 一句话结论：Lab 文档负责把“怎么实现”讲清楚，每一篇对应一个可运行能力或一组关键代码。

返回：[文档总导航](../README.md)

---

## 1. 规划中的 Lab

| Lab | 主题 | 状态 | 对应阶段 |
|---|---|---|---|
| [tool-calling.md](tool-calling.md) | 工具契约、参数校验、高危工具确认 | 待创建 | M8 / Week 1 |
| [state-and-checkpoint.md](state-and-checkpoint.md) | 状态机、条件边、Checkpoint、Human-in-the-loop | 待创建 | M9 / Week 2 |
| [mcp-integration.md](mcp-integration.md) | MCP Server / Client、权限边界、审计 | 待创建 | M10 / Week 3 |
| [eval-harness.md](eval-harness.md) | 评测集、轨迹断言、指标报告 | 待创建 | M11 / Week 4 |

---

## 2. Lab 文档模板

```md
# Lab：标题

> 一句话结论：这个 Lab 实现什么能力。

## 0. 对应代码
## 1. 能力边界
## 2. 架构图
## 3. 关键实现
## 4. 运行方式
## 5. 验证结果
## 6. 常见失败
## 7. 企业级替代方案
```

---

## 3. Lab 与 week 文档的区别

| 文档类型 | 关注点 |
|---|---|
| `learning/week-x` | 学了什么、遇到什么问题、如何复盘 |
| `labs/xxx` | 这个能力具体怎么实现、怎么运行、怎么验证 |
| `decisions/xxx` | 为什么这样选型、代价是什么 |
| `incident-cards/xxx` | 某个具体故障如何被发现与修复 |

四类文档职责不同，不要混写。
