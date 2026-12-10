# 证据资产

> 一句话结论：这里保存可复现的请求、截图和 Trace，用来证明文档里描述的能力确实运行过。

返回：[文档总导航](../docs/README.md)

---

## 1. 目录结构

```text
evidence/
├── README.md
├── curl-examples.md
├── screenshots/
└── traces/
```

---

## 2. 放什么

| 类型 | 放什么 | 不放什么 |
|---|---|---|
| screenshots | 门户、问答页、Agent 轨迹、成本看板 | 大量重复截图 |
| traces | 一次完整调用的事件 JSON | 包含真实用户隐私的数据 |
| curl-examples | 可直接复制的请求 | 需要真实密钥的硬编码命令 |

---

## 3. 截图命名

```text
{三位编号}-{topic}.png
```

示例：

```text
001-m7-portal.png
002-agent-trace.png
003-cost-dashboard.png
```

每张截图在文档中引用时必须配一句说明：

```md
![M7 门户](./screenshots/001-m7-portal.png)

图：M7 统一门户，聚合问答、Agent、流式、Wiki、成本和评估入口。
```

---

## 4. Trace 脱敏

公开 Trace 前检查：

```text
不包含真实 API Key
不包含真实用户手机号、订单号、身份证号
不包含内部 Token
必要时替换为 ORD-DEMO-001 这类占位值
```

---

## 5. 当前资产

- [curl-examples.md](curl-examples.md)：M7 核心接口请求示例
- `screenshots/`：待补充
- `traces/`：待补充
