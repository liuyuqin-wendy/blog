---
title: "推理优化自学路线（草稿）"
date: 2026-12-12
draft: true
tags: ["推理优化", "学习笔记"]
categories: ["推理优化"]
summary: "一个后端/平台工程师转向 LLM 推理优化需要补的课，以及我给自己排的顺序。"
ShowToc: true
---

<!-- 写作模板：改 draft 为 false 即发布 -->

## 我现在的起点

- 熟悉：K8s、容器、调度、监控
- 半懂：GPU 基础、CUDA 编程
- 不懂：transformer 内部结构、显存管理细节

## 补课顺序（暂定）

1. **一次推理的完整链路**：从 HTTP 请求到 token 输出，中间经过哪些组件
2. **显存都花在哪**：权重、KV cache、激活值，各自的量级
3. **KV cache 优化**：PagedAttention、prefix caching、GQA/MQA
4. **batching**：static batching vs continuous batching，吞吐与时延的取舍
5. **量化**：INT8/FP8/AWQ/GPTQ 各自适合什么场景
6. **调度层**：vLLM 与 SGLang 的调度策略差异

## 每个阶段要产出的东西

> 学习笔记不是抄书，每个阶段至少写一篇「我原来以为是 X，实际是 Y」。

## 待验证的问题

- [ ] continuous batching 在长尾请求下会不会反而拖慢 P99
- [ ] prefix cache 命中率对显存的真实影响
