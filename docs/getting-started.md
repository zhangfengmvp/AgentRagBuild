# 5 分钟跑起来

> 一句话结论：本文帮助你用最小步骤启动 M7 作品集，并验证问答、Agent、Wiki、成本和评估入口是否可用。

- 适合读者：第一次打开本仓库的人
- 前置条件：JDK 17、Maven、Docker
- 阅读时间：5–10 分钟
- 对应阶段：[M7 作品集](../stages/M7-portfolio/README.md)

---

## 0. 你需要准备什么

| 项目 | 要求 | 说明 |
|---|---|---|
| JDK | 17 | Maven 编译与 Spring Boot 启动 |
| Maven | 3.8+ | 本地构建 |
| Docker | 可用 | 启动 Qdrant 向量库 |
| 百炼 API Key | 必需 | 仅在本地环境变量中配置，不写入仓库 |
| Python | 可选 | 仅真 RAGAS 离线评估需要 |

安全约定：

```text
.env、.env.* 已被 .gitignore 忽略。
文档中只使用 sk-xxxx 占位符，不提交真实 Key。
```

---

## 1. 启动 Qdrant

在仓库根目录执行：

```bash
cd stages/M7-portfolio
docker compose up -d
```

确认 Qdrant 可用：

```text
Qdrant HTTP: http://localhost:6333
Qdrant gRPC: localhost:6334
```

---

## 2. 设置 Key 并入库

```bash
export DASHSCOPE_API_KEY=sk-xxxx
curl -X POST http://localhost:8084/api/ingest
```

预期结果：

```text
首次入库 Java 语料，并构建 LLM Wiki 图谱。
如果未入库直接问答，系统会如实说明检索不到资料。
```

---

## 3. 启动 M7

```bash
cd stages/M7-portfolio
mvn spring-boot:run
```

打开统一门户：

```text
http://localhost:8084/
```

---

## 4. 核心入口冒烟检查

| 能力 | 地址 | 你应该看到什么 |
|---|---|---|
| 统一门户 | `http://localhost:8084/` | 7 个能力卡片 |
| 增强问答 | `http://localhost:8084/ask` | 带引用回答与阶段可视化 |
| Agent 编排 | `http://localhost:8084/agent` | ReAct 轨迹与工具调用 |
| 流式 Agent | `http://localhost:8084/stream-agent` | SSE 时间线与打字机答案 |
| LLM Wiki | `http://localhost:8084/wiki` | 实体 / 关系浏览页 |
| 状态自检 | `http://localhost:8084/status` | Qdrant / Key 连通性 |
| 成本看板 | `http://localhost:8084/api/metrics/cost` | token 与成本统计 JSON |
| 最近评估 | `http://localhost:8084/api/eval/recent` | 最近评估记录 JSON |
| Prometheus | `http://localhost:8084/actuator/prometheus` | Micrometer 指标 |

更多可复制请求见 [curl-examples.md](../evidence/curl-examples.md)。

---

## 5. 常见问题

### 5.1 问答没有引用

原因通常是：

```text
1. 没有先调用 /api/ingest
2. Qdrant 没有启动
3. 查询与语料无关
4. Key 无效或额度耗尽
```

按顺序检查 `/status` 和容器状态。

---

### 5.2 启动失败

优先检查：

```bash
java -version
mvn -v
docker ps
```

并确认端口：

```text
8084：M7 应用
6333：Qdrant HTTP
6334：Qdrant gRPC
```

---

### 5.3 成本看板为空

成本数据来自真实模型调用。先访问 `/ask` 或 `/agent` 发起一次问答，再刷新 `/api/metrics/cost`。

---

## 6. 下一步

- 想理解系统链路：看 [架构总览](architecture.md)
- 想系统学习：看 [4 周学习总览](learning/week-0-overview.md)
- 想看源码细节：回到 [M7 README](../stages/M7-portfolio/README.md)
