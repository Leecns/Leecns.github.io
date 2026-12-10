#!/usr/bin/env bash
# 构建后检查：确认现有文章和页面都生成在原来的网址上。
# 用法: bash tools/check-build.sh [public 目录]
set -u
PUBLIC="${1:-public}"
fail=0

check() { # 路径 [页面里应出现的文字]
  local f="$PUBLIC/$1"
  if [ ! -s "$f" ]; then
    echo "::error::缺少页面 $1"; fail=1; return
  fi
  if [ -n "${2:-}" ] && ! grep -qF -- "$2" "$f"; then
    echo "::error::$1 里找不到「$2」"; fail=1; return
  fi
  echo "ok  $1"
}

# 8 篇文章（网址与旧站一致）
check "2019/05/05/my-first/index.html"    "my first"
check "2019/05/07/Dream-life/index.html"  "Dream life"
check "2019/05/16/thoughts/index.html"    "thoughts"
check "2019/05/22/Opinions/index.html"    "Opinions"
check "2019/05/22/记一件小事/index.html"   "记一件小事"
check "2019/05/30/resume/index.html"      "resume.md"
check "2019/06/07/Hope/index.html"        "Hope"
check "2019/06/13/接上次杂谈/index.html"   "接上次杂谈"

# 首页、归档、标签、分类
check "index.html"                    "lang=\"en\""
check "archives/index.html"
check "archives/2019/05/index.html"
check "archives/2019/06/index.html"
check "tags/index.html"
check "tags/Hope/index.html"           "接上次杂谈"
check "categories/index.html"
check "categories/Life/index.html"     "Hope"
check "categories/赚钱/index.html"      "接上次杂谈"
check "css/main.css"

# 模板没渲染干净的痕迹
if grep -rlE '\{\{|\{%|<%' "$PUBLIC" --include='*.html' | head -5 | grep .; then
  echo "::error::上面这些页面里有未渲染的模板标记"; fail=1
fi

posts=$(find "$PUBLIC/2019" -name index.html | wc -l)
echo "文章页数量: $posts"
[ "$posts" -eq 8 ] || { echo "::error::文章页应为 8 个，实际 $posts 个"; fail=1; }

[ "$fail" -eq 0 ] && echo "::notice::构建检查通过：8 篇文章及标签、分类、归档页面均已生成"
exit "$fail"
