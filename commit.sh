#!/bin/bash
# ============================================================
# commit.sh — 一键提交并推送 Hugo 博客到 GitHub
# 用法：
#   ./commit.sh                          # 自动生成 commit message
#   ./commit.sh "新增了一篇文章"            # 自定义 commit message
# ============================================================
set -e

cd "$(dirname "$0")"

# --- 第一步：看看改了什么 ---
echo "========================================"
echo "  当前改动："
echo "========================================"
git status --short
echo ""

# --- 第二步：确定 commit message ---
if [ -z "$1" ]; then
    # 没有传参，自动生成一条 message
    MSG="update: $(date '+%Y-%m-%d %H:%M')"
    echo ">>> 未指定 message，使用默认：$MSG"
else
    MSG="$1"
    echo ">>> Commit message: $MSG"
fi
echo ""

# --- 第三步：确认 ---
read -r -p ">>> 确认提交并推送？[Y/n] " REPLY
REPLY=${REPLY:-Y}
if [ "$REPLY" != "Y" ] && [ "$REPLY" != "y" ]; then
    echo "已取消。"
    exit 0
fi

# --- 第四步：暂存所有改动 ---
echo ""
echo ">>> 正在 git add..."
git add .

# --- 第五步：提交 ---
echo ">>> 正在 git commit..."
git commit -m "$MSG"

# --- 第六步：推送 ---
echo ">>> 正在 git push..."
git push origin master

echo ""
echo "========================================"
echo "  ✓ 完成！"
echo "========================================"
