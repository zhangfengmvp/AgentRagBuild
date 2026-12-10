# CodeBuddy 可复用工程资产

> 一句话结论：本目录只保存可公开复用的学习规则、技能和命令，不保存本地会话缓存。

返回：[项目文档导航](../docs/README.md)

---

## 1. 目录约定

```text
.codebuddy/
├── README.md      本文件
├── rules/         学习规则与工程约束
├── skills/        可复用的流程资产
└── commands/      自定义斜杠命令
```

---

## 2. 什么应该进入 Git

| 类型 | 是否进入 Git | 示例 |
|---|---|---|
| 规则 | 是 | `rules/agent-learning.mdc` |
| 技能 | 是 | `skills/agent-module-learning/SKILL.md` |
| 命令 | 是 | `commands/learn-agent-module.md` |
| 本地会话数据 | 否 | `.codebuddy/projects/`、缓存、临时文件 |

`.gitignore` 已按上述原则调整。

---

## 3. 规划中的资产

| 路径 | 状态 | 用途 |
|---|---|---|
| `rules/agent-learning.mdc` | 待创建 | 固化“新增 Agent 模块学习”的固定流程 |
| `skills/agent-module-learning/SKILL.md` | 待创建 | 新模块学习的 Skill 模板 |
| `commands/learn-agent-module.md` | 待创建 | `/learn-agent-module` 命令 |
| `commands/stage-plan.md` | 待创建 | `/stage-plan` 命令 |
| `commands/eval-checklist.md` | 待创建 | `/eval-checklist` 命令 |
| `commands/interview-pack.md` | 待创建 | `/interview-pack` 命令 |

---

## 4. 设计目标

这些资产不是为了“自动化一切”，而是为了避免每次学习新模块时重复组织：

```text
提示词
学习路径
验收标准
文档结构
评测清单
面试表达
```

后续每学一个新模块，只需要提供：

```text
模块名
学习目标
是否集成现有项目
特殊约束
```

然后按固定流程产出计划、代码、文档和证据。
