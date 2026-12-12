#!/usr/bin/env bash
# WhoWiki — 用 AI agent + 網路搜尋（z.ai Web Search MCP）查詢/更新人物百科
#
# 用法：
#   ./run.sh search "<關鍵字>"            即時網路搜尋
#   ./run.sh new <slug> "<中文名>"         研究並建立新人物頁 people/<slug>.md
#   ./run.sh update <slug>                抓最新資訊更新人物頁
#   ./run.sh ask "<問題>"                 帶著整個 wiki 上下文問問題
#   ./run.sh list                         列出所有人物
#   ./run.sh sync-index                   由 people/*.md 重建 index.md 索引表
#   ./run.sh serve                        本地預覽 GitHub Pages（Jekyll）
#   ./run.sh deploy                       提交已暫存的檔案並推送至遠端
#
# 環境變數：
#   ZAI_TOKEN            z.ai API Key（沒設會自動讀 ~/.zshrc.secrets）
#   WHO_WIKI_MODEL       指定 pi 模型，例如 glm-5.3-flash（預設沿用 pi 目前的模型）
set -euo pipefail
cd "$(dirname "$0")"

MCP_NAME="web-search-prime"
MCP_URL="https://api.z.ai/api/mcp/web_search_prime/mcp"
TODAY="$(date +%F)"

die() { echo "❌ $*" >&2; exit 1; }

load_key() {
  if [[ -z "${ZAI_TOKEN:-}" || ${#ZAI_TOKEN} -lt 20 ]]; then
    if [[ -f "$HOME/.zshrc.secrets" ]]; then
      set -a; # shellcheck disable=SC1091
      source "$HOME/.zshrc.secrets"; set +a
    fi
  fi
  [[ -n "${ZAI_TOKEN:-}" && ${#ZAI_TOKEN} -ge 20 ]] \
    || die "找不到有效的 ZAI_TOKEN（請設環境變數或加到 ~/.zshrc.secrets）"
}

ensure_mcp() {
  load_key
  # 每次重新註冊，讓輪替過的 key 立刻生效（.pi/ 已加入 .gitignore）
  (
    umask 077
    pi mcp add -l "$MCP_NAME" --url "$MCP_URL" \
      --header "Authorization=Bearer $ZAI_TOKEN" >/dev/null
  )
}

run_pi() { # run_pi "<prompt>"
  # -a：信任專案 .pi/mcp.json（只在這次指令生效）；--no-session 避免污染呼叫端 session
  local args=(-p -a --no-session)
  [[ -n "${WHO_WIKI_MODEL:-}" ]] && args+=(--model "$WHO_WIKI_MODEL")
  pi "${args[@]}" "$1"
}

slug_file() { echo "people/$1.md"; }

require_page() {
  [[ -f "$(slug_file "$1")" ]] || die "找不到 people/$1.md（可用 ./run.sh list 看有哪些）"
}

cmd_search() {
  [[ $# -ge 1 ]] || die "用法：./run.sh search \"<關鍵字>\""
  ensure_mcp
  run_pi "用 webSearchPrime 工具搜尋：$*

回傳格式（正體中文）：
1. 每條結果一行：標題 — URL — 一句摘要
2. 最多 6 條，優先近 3 個月的資訊
3. 不要寫檔案，只回覆內容。"
}

cmd_new() {
  local slug="${1:-}" title="${2:-}"
  [[ -n "$slug" && -n "$title" ]] || die "用法：./run.sh new <slug> \"<中文名>\""
  [[ -f "$(slug_file "$slug")" ]] && die "people/$slug.md 已存在，改用 ./run.sh update $slug"
  ensure_mcp
  run_pi "你是 WhoWiki（厲害人物百科）的研究員，要為「${title}」建立人物頁。

步驟：
1. 用 webSearchPrime 搜尋 4-6 次：生平背景、主要成就、最新近況（近一年）、代表性語錄。
2. 讀 templates/person.md 範本，以及 people/ 下任意一頁當格式範例。
3. 寫入 $(slug_file "$slug")，要求：
   - 正體中文（台灣）用語
   - frontmatter 必須有：layout: page、title（英文名即可）、name（中文名＋英文名）、fields、tags、updated: $TODAY
   - 段落：生平 / 成就 / 思維模式 / 語錄 / 相關人物（可用 [[slug]] 串連既有頁面）/ 來源
   - 「來源」段必須放搜尋結果中的真實 URL，至少 3 個
   - 不確定的事不要寫；不動 index.md、README.md
4. 完成後用 3-5 行回報你建立的頁面與內容重點。"
  cmd_sync_index
  echo "✅ 已建立 $(slug_file "$slug") 並更新索引"
}

cmd_update() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "用法：./run.sh update <slug>"
  require_page "$slug"
  ensure_mcp
  run_pi "更新 WhoWiki 人物頁 $(slug_file "$slug")。

1. 先讀該檔案，了解現有內容與最後更新日期（frontmatter updated）。
2. 用 webSearchPrime 搜尋該人物 updated 之後的最新動態（新聞、新成就、職位變化、近況），至少 3 次。
3. 更新檔案：
   - 修正過時內容、補充重要新事件到「成就」或「生平」
   - frontmatter updated 改成 $TODAY
   - 「來源」段補上這次查到的新 URL（保留舊的）
   - 保持原本結構與正體中文（台灣）用語；不確定的資訊標註「待查證」
   - 不動 index.md、README.md
4. 回報：這次更新了什麼、資訊來源日期。"
  cmd_sync_index
  echo "✅ 已更新 $(slug_file "$slug") 並重建索引"
}

cmd_ask() {
  [[ $# -ge 1 ]] || die "用法：./run.sh ask \"<問題>\""
  ensure_mcp
  run_pi "你是 WhoWiki 的顧問。先讀 people/ 下所有人物頁掌握現有資料，再回答問題：

問題：$*

要求：
- 以人物頁內容為主，必要時用 webSearchPrime 補最新資訊
- 回答用正體中文（台灣），引用來源時附 URL
- 不要寫入或修改任何檔案。"
}

cmd_list() {
  echo "📄 人物頁："
  for f in people/*.md; do
    [[ -e "$f" ]] || { echo "（目前沒有）"; return; }
    local t
    t=$(grep -m1 '^title:' "$f" | sed 's/^title:[[:space:]]*//')
    printf '  %-24s %s\n' "$(basename "$f" .md)" "$t"
  done
}

cmd_sync_index() {
  python3 - <<'PY'
import re, pathlib
people = sorted(pathlib.Path('people').glob('*.md'))
rows = []
for p in people:
    text = p.read_text(encoding='utf-8')
    fm = re.match(r'---\n(.*?)\n---', text, re.S)
    fm = fm.group(1) if fm else ''
    title = re.search(r'^title:\s*(.+)$', fm, re.M)
    fields = re.search(r'^fields:\s*\[(.*?)\]', fm, re.M)
    title = title.group(1).strip() if title else p.stem
    fields = fields.group(1).replace(',', '、') if fields else '—'
    rows.append(f"| [{title}](people/{p.stem}) | {fields} |")
block = "| 人物 | 領域 |\n|---|---|\n" + "\n".join(rows)
idx = pathlib.Path('index.md')
s = idx.read_text(encoding='utf-8')
s2 = re.sub(r'(<!-- PEOPLE:START -->).*?(<!-- PEOPLE:END -->)',
            lambda m: m.group(1) + "\n" + block + "\n" + m.group(2), s, flags=re.S)
if s2 != s:
    idx.write_text(s2, encoding='utf-8')
    print("index.md 索引已重建（%d 頁）" % len(rows))
else:
    print("index.md 索引已是最新（%d 頁）" % len(rows))
PY
}

cmd_serve() {
  if command -v bundle >/dev/null && [[ -f Gemfile ]]; then
    bundle exec jekyll serve --livereload
  elif command -v jekyll >/dev/null; then
    jekyll serve --livereload
  else
    die "沒有 jekyll。安裝：gem install jekyll 或改看線上版 https://tboydar.github.io/whowiki"
  fi
}

cmd_deploy() {
  if git diff --cached --quiet; then
    echo "沒有已暫存的變更。請先用 git add 指定要發布的檔案。"
    return 0
  fi
  git diff --cached --check
  git commit -m "whowiki: update ${1:-$(date +%F)}"
  git push
  echo "✅ 已推送，GitHub Pages 會自動重建"
}

usage() { sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; }

case "${1:-}" in
  search) shift; cmd_search "$@" ;;
  new) shift; cmd_new "$@" ;;
  update) shift; cmd_update "$@" ;;
  ask) shift; cmd_ask "$@" ;;
  list) cmd_list ;;
  sync-index) cmd_sync_index ;;
  serve) cmd_serve ;;
  deploy) shift; cmd_deploy "$@" ;;
  -h|--help|help|"") usage ;;
  *) die "未知指令：$1（./run.sh help 看用法）" ;;
esac
