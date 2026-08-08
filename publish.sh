#!/bin/bash
# ============================================================
# publish.sh — Hugo 博客一键发布脚本
#
# 用法：
#   ./publish.sh                           # 自动提交并推送所有改动
#   ./publish.sh "修改了配色"                # 自定义 commit message
#   ./publish.sh -p "我的新文章"             # 创建新文章 + 推送
#   ./publish.sh -p "标题" "标签1,标签2"     # 创建带标签的新文章
#
# 推送后 GitHub Actions 会自动构建部署，无需本地安装 Hugo。
# ============================================================
set -e

cd "$(dirname "$0")"

# ============================================================
# 颜色输出
# ============================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()  { echo -e "${CYAN}[INFO]${NC}  $1"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $1"; }
err()   { echo -e "${RED}[ERR]${NC}   $1"; }

# ============================================================
# 第一步：检查 Git 远程仓库
# ============================================================
REMOTE=$(git remote get-url origin 2>/dev/null || true)
if [ -z "$REMOTE" ]; then
    err "未设置 Git 远程仓库！请先运行："
    echo ""
    echo "  git remote add origin git@github.com:<你的用户名>/<你的仓库>.git"
    echo ""
    echo "  然后去 GitHub 仓库 Settings → Pages → Source 选择 \"GitHub Actions\""
    exit 1
fi
info "远程仓库: $REMOTE"

# ============================================================
# 第二步：解析参数
# ============================================================
MODE="push"
COMMIT_MSG=""
POST_TITLE=""
POST_TAGS=""

if [ "$1" = "-p" ] || [ "$1" = "--post" ]; then
    MODE="new_post"
    POST_TITLE="$2"
    POST_TAGS="$3"
    if [ -z "$POST_TITLE" ]; then
        err "请指定文章标题，例如："
        echo "  ./publish.sh -p \"我的新文章\""
        exit 1
    fi
    COMMIT_MSG="new post: $POST_TITLE"
elif [ -n "$1" ]; then
    COMMIT_MSG="$1"
else
    COMMIT_MSG="update: $(date '+%Y-%m-%d %H:%M')"
fi

# ============================================================
# 第三步：创建新文章（仅在 new_post 模式）
# ============================================================
if [ "$MODE" = "new_post" ]; then
    POST_DATE=$(date '+%Y-%m-%d')
    POST_SLUG=$(echo "$POST_TITLE" | sed 's/[^a-zA-Z0-9一-鿿]/-/g' | sed 's/-\+/-/g' | sed 's/^-//' | sed 's/-$//')
    # 如果全是中文，用日期做目录名
    if [ -z "$POST_SLUG" ] || [ ${#POST_SLUG} -lt 2 ]; then
        POST_SLUG="post-$(date '+%Y%m%d%H%M')"
    fi
    POST_DIR="content/blog/$POST_SLUG"
    POST_FILE="$POST_DIR/index.md"
    IMG_DIR="static/img/$POST_SLUG"

    if [ -f "$POST_FILE" ]; then
        err "文章已存在: $POST_FILE"
        exit 1
    fi

    mkdir -p "$POST_DIR"
    mkdir -p "$IMG_DIR"

    cat > "$POST_FILE" << EOF
---
title: "$POST_TITLE"
date: $POST_DATE
lastmod: $POST_DATE
draft: false
description: ""
categories: []
tags: [${POST_TAGS}]
image: ""
---

## 前言

写点什么...

<!--more-->

## 正文

开始写作吧。
EOF

    ok "文章已创建: $POST_FILE"
    ok "图片目录:   $IMG_DIR/ （文章配图放这里）"
    echo ""
    read -r -p ">>> 现在可以编辑文章，编辑完成后按 Enter 继续推送..."
fi

# ============================================================
# 第四步：显示改动
# ============================================================
echo ""
echo "========================================"
echo "  当前改动："
echo "========================================"
git status --short
echo ""

if git diff --quiet && git diff --cached --quiet; then
    warn "没有需要提交的改动，跳过。"
    exit 0
fi

# ============================================================
# 第五步：确认并推送
# ============================================================
echo ">>> Commit message: ${CYAN}$COMMIT_MSG${NC}"
echo ""

read -r -p ">>> 确认提交并推送？[Y/n] " REPLY
REPLY=${REPLY:-Y}
if [ "$REPLY" != "Y" ] && [ "$REPLY" != "y" ]; then
    info "已取消。"
    exit 0
fi

echo ""
info "正在 git add..."
git add .

info "正在 git commit..."
git commit -m "$COMMIT_MSG"

info "正在 git push..."
git push origin master

echo ""
echo "========================================"
ok "推送成功！"
echo "========================================"
echo ""
echo "  GitHub Actions 正在自动构建部署..."
echo "  几分钟后访问: $(grep 'baseURL' hugo.toml | sed \"s/.*'\(.*\)'.*/\1/\" || echo '你的网站')"
echo ""
