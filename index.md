---
layout: page
title: WhoWiki 🧠
permalink: /
---

# WhoWiki

> 收集有趣、厲害、值得研究的人物 — 生平、成就、思維模式、語錄與來源。
> 每一頁都可用 `./run.sh` 透過 AI agent + 網路搜尋即時查詢與更新。

## 人物索引

<!-- PEOPLE:START -->
| 人物 | 領域 |
|---|---|
| [Andrej Karpathy](people/andrej-karpathy) | AI、 深度學習、 教育 |
| [Elon Musk](people/elon-musk) | 企業家、 工程、 太空、 電動車 |
| [Matt Pocock](people/matt-pocock) | TypeScript、 AI 工程、 教育 |
<!-- PEOPLE:END -->

## 快速指令

```bash
./run.sh search "Andrej Karpathy latest news"   # 即時網路搜尋
./run.sh new <slug> "<中文名>"                   # 研究並建立新人物頁
./run.sh update <slug>                          # 抓最新資訊更新人物頁
./run.sh ask "<任何關於這些人物的問題>"            # 帶著整個 wiki 上下文問問題
./run.sh list                                   # 列出所有人物
./run.sh sync-index                             # 重建本頁人物索引
./run.sh serve                                  # 本地預覽 GitHub Pages（需要 Jekyll）
```
