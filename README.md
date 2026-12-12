# WhoWiki 🧠

> 收集有趣、厲害、值得研究的人物 — 用 Markdown 寫，GitHub Pages 自動上線。

## 專案簡介

WhoWiki 是一個「厲害人物」百科 repo。每個人一篇 Markdown，整理可長期複習、可持續更新的資料：

- **生平** — 從哪裡來、怎麼開始
- **成就** — 做過什麼厲害的事
- **思維模式** — 他怎麼想事情（可複製的心智模型）
- **語錄** — 有代表性的話
- **來源** — 書、訪談、影片連結

內容以正體中文（台灣）撰寫，透過 Jekyll 與 GitHub Pages 發佈；`run.sh` 則提供 AI agent + 網路搜尋的研究、更新與索引指令。

## 功能亮點

- 固定的人物頁結構，方便比較不同人物的生平、成就與心智模型
- `run.sh new` / `run.sh update` 會用網路搜尋補齊或更新人物資料
- `run.sh sync-index` 會從 `people/*.md` 的 frontmatter 重建 `index.md` 人物索引
- push 到 `main` 後由 GitHub Actions 自動建置並部署 GitHub Pages

## 目前收錄

| 人物 | 領域 |
|---|---|
| [Andrej Karpathy](people/andrej-karpathy.md) | AI、深度學習、教育 |
| [Elon Musk](people/elon-musk.md) | 企業家、工程、太空、電動車 |
| [Matt Pocock](people/matt-pocock.md) | TypeScript、AI 工程、教育 |

## 線上閱讀

📖 **https://tboydar.github.io/whowiki**

## 使用方式

### 環境需求

內容本身不需要安裝套件；使用 `run.sh` 的 AI 指令前需要：

- `bash` 與 `python3`
- `pi` CLI 可在 `PATH` 中執行
- z.ai API key：設定 `ZAI_TOKEN` 環境變數，或寫入 `~/.zshrc.secrets`（不要提交進 repo）
- 可選：用 `WHO_WIKI_MODEL` 指定 `pi` 模型，例如 `glm-5.3-flash`

### 常用指令

```bash
./run.sh search "Andrej Karpathy latest news"   # 即時網路搜尋
./run.sh new <slug> "<中文名>"                   # 研究並建立新人物頁
./run.sh update <slug>                          # 抓最新資訊更新人物頁
./run.sh ask "<任何關於這些人物的問題>"            # 帶著整個 wiki 上下文問問題
./run.sh list                                   # 列出所有人物
./run.sh sync-index                             # 重建 index.md 人物索引
./run.sh serve                                  # 本地預覽 GitHub Pages（需要 Jekyll）
```

### 發布前檢查

先選擇要公開的檔案，檢查暫存區，再提交並推送。以下用更新人物頁與索引為例。

```bash
git add -- people/andrej-karpathy.md index.md
git diff --cached
./run.sh deploy
```

`deploy` 只提交已暫存的變更，推送時也會包含分支上尚未推送的提交。請將包含金鑰的 `.pi/` 設定、個人筆記和未查證的草稿留在本機。

## 如何新增人物

建議直接使用 AI 研究流程：

```bash
./run.sh new <slug> "<中文名>"
```

也可以手動新增：

1. 複製 [`templates/person.md`](templates/person.md) 到 `people/<slug>.md`
2. 填內容，並補齊 frontmatter：`layout`、`title`、`name`、`fields`、`tags`、`updated`
3. 執行 `./run.sh sync-index` 重建 `index.md`，並把人物加進上方「目前收錄」表格
4. 送出 PR 或直接 push — GitHub Pages 會自動重建

## 怎麼查一段人物簡介？

以 [Andrej Karpathy 詞條](people/andrej-karpathy.md) 為例，先把「曾在兩所學校取得學位、兩度任職同一家公司」拆成能逐筆核對的事件，再查[本人履歷](https://karpathy.ai/)。

| 容易混淆的地方 | 可由本人履歷確認的資訊 |
| --- | --- |
| 碩士與博士在哪裡完成？ | 碩士在英屬哥倫比亞大學，博士在史丹佛大學。 |
| 第一次加入 OpenAI 是在 Tesla 之前或之後？ | 2015–2017 年任職 OpenAI，2017–2022 年轉往 Tesla，2023–2024 年再度任職 OpenAI。 |

填寫[人物範本](templates/person.md)時，將時間線放進「生平」，把編者從作品歸納出的習慣放進「思維模式」。語錄若找不到原文、影片時間或逐字稿，先改寫成有出處的摘要，保留讀者查證的線索。

## 本地預覽與驗證

```bash
bash -n run.sh        # 檢查 shell 語法
./run.sh sync-index   # 確認人物索引與 people/*.md 同步
./run.sh serve        # 本地預覽（需要已安裝 Jekyll）
```

若本地沒有 Jekyll，可依你的 Ruby 環境安裝必要 gem 後再執行 `./run.sh serve`；也可以直接 push 後看線上版：

```bash
gem install jekyll minima jekyll-seo-tag
```

## 專案結構

```text
.
├── index.md                  # GitHub Pages 首頁與人物索引
├── people/                   # 人物頁，每人一篇 Markdown
│   ├── andrej-karpathy.md
│   ├── elon-musk.md
│   └── matt-pocock.md
├── templates/person.md       # 新人物頁範本
├── run.sh                    # 搜尋、研究、更新、索引、預覽與部署指令
├── _config.yml               # Jekyll / GitHub Pages 設定
└── .github/workflows/pages.yml  # GitHub Pages 部署流程
```

## GitHub Pages 設定

`_config.yml` 控制線上版的建置與呈現：

- `url` + `baseurl`：組出線上版網址；fork 或改部署位置時要一起調整
- `theme: minima`：使用 Jekyll 的 minima 主題
- `header_pages`：控制要出現在網站導覽列的頁面
- `markdown: kramdown` 與 `input: GFM`：以 GitHub Flavored Markdown 寫內容
- `plugins: jekyll-seo-tag`：產生基本的 SEO metadata

## 常見問題

### `找不到有效的 ZAI_TOKEN`

`search`、`new`、`update`、`ask` 都需要 z.ai API key。請設定環境變數：

```bash
export ZAI_TOKEN="你的 z.ai API key"
```

或把 `ZAI_TOKEN=...` 寫進 `~/.zshrc.secrets`；不要把這個檔案或 key 提交進 repo。

### `pi` 指令不存在

`run.sh` 的 AI 功能透過 `pi` CLI 執行。請先確認 `pi` 已安裝，且 `command -v pi` 找得到執行檔。

### `index.md` 的人物索引怎麼產生？

`./run.sh sync-index` 會讀取 `people/*.md` frontmatter 裡的 `title` 與單行 YAML array 格式的 `fields`，重建 `index.md` 中 `<!-- PEOPLE:START -->` 到 `<!-- PEOPLE:END -->` 的表格。

## 授權

內容採 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)（引用來源請註明）。
