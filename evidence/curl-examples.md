# M7 核心接口请求示例

> 一句话结论：本文提供 M7 作品集的常用 curl 命令，方便快速验证服务状态、入库、成本和评估入口。

- 前置条件：M7 已启动，端口 `8084`
- 相关文档：[getting-started.md](../docs/getting-started.md)
- 安全约定：示例中的 Key 只使用占位符

---

## 0. 通用变量

```bash
export BASE_URL=http://localhost:8084
export DASHSCOPE_API_KEY=sk-xxxx
```

---

## 1. 首次入库

```bash
curl -X POST "$BASE_URL/api/ingest"
```

预期：

```text
首次写入 Java 语料并构建 LLM Wiki 图谱。
```

---

## 2. 状态自检

```bash
curl "$BASE_URL/status"
```

关注：

```text
Qdrant 是否连通
DASHSCOPE_API_KEY 是否配置
```

---

## 3. 成本看板

```bash
curl "$BASE_URL/api/metrics/cost"
```

关注字段：

```text
totalTokens
totalCalls
totalCost
recent[].stage
```

---

## 4. 最近评估

```bash
curl "$BASE_URL/api/eval/recent"
```

预期：

```text
返回最近 Java LLM Judge / RAGAS 评估记录。
```

---

## 5. Prometheus 指标

```bash
curl "$BASE_URL/actuator/prometheus"
```

可关注：

```text
rag.cache.hits
rag.cache.misses
管道阶段计时指标
工具调用计数
Agent 步数计数
```

---

## 6. 页面入口

以下能力建议用浏览器访问，而不是 curl：

| 能力 | 地址 |
|---|---|
| 统一门户 | `http://localhost:8084/` |
| 增强问答 | `http://localhost:8084/ask` |
| Agent 编排 | `http://localhost:8084/agent` |
| 流式 Agent | `http://localhost:8084/stream-agent` |
| LLM Wiki | `http://localhost:8084/wiki` |

---

## 7. 注意事项

```text
1. 不要提交真实 API Key。
2. 入库接口只需要首次或语料变更后执行。
3. 成本数据来自真实模型调用，空看板通常是还没发起问答。
```
