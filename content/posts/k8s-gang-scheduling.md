---
title: "K8s 调度器笔记：Gang Scheduling 到底解决了什么问题"
date: 2026-12-10
draft: true
tags: ["Kubernetes", "调度", "AI Infra"]
categories: ["调度"]
summary: "从一次训练任务全部 Pending 的排查开始，讲清楚为什么默认调度器排不开分布式训练。"
ShowToc: true
---

<!--
  这是一篇写作模板。draft: true 的文章不会发布，
  写完后把上面 draft 改成 false 即可。
-->

## 问题现象

> 描述线上/实验环境里看到的现象：多少 Pod Pending、调度器日志怎么报的、复现条件是什么。

## 为什么会这样

> 解释根因。默认调度器是逐个 Pod 调度的，没有「整组任务一起成功」的语义。

## Gang Scheduling 的做法

> 讲清「要么全排上，要么一个都不排」的逻辑，以及常见的实现（Volcano / Coscheduling 插件）。

```yaml
# 放一段关键配置
apiVersion: scheduling.volcano.sh/v1beta1
kind: PodGroup
metadata:
  name: training-job
spec:
  minMember: 8
```

## 我的结论

> 一句能直接抄走的话。

## 参考

- [Kubernetes 调度框架文档](https://kubernetes.io/docs/concepts/scheduling-eviction/scheduling-framework/)
