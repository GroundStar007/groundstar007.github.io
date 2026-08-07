#!/bin/sh
# 指定使用 sh 解释器来运行此脚本

# 如果脚本有任何错误（命令执行失败），则立即退出脚本，防止错误累积
set -e

# --- 第一步：获取提交信息 ---
# 接收脚本运行时传入的第一个参数作为 commit message（提交说明）
MSG="$1"

# 检查变量 MSG 是否为空（-z 表示字符串长度为0）
if [ -z "$MSG" ]; then
    # 如果为空，打印提示信息
    echo "Commit message is required"
    # 退出脚本，返回错误代码 1
    exit 1
fi

# --- 第二步：构建与部署网页 ---
# 在终端打印提示信息
echo "Building site..."
# 运行 Hugo 命令，将 Markdown 源文件编译成静态 HTML 文件（默认输出到 public 目录）
hugo

# 进入存放生成的静态文件的 public 目录
cd public

# 将 public 目录下的所有文件变动添加到 Git 暂存区
git add .

# 提交这些变动，使用之前传入的 MSG 作为提交信息
git commit -m "$MSG"

# 打印提示信息
echo "Pushing to GitHub Pages..."
# 将生成的静态网页推送到远程仓库（通常是 GitHub Pages 对应的仓库）的主分支
git push origin main

# --- 第三步：备份源代码 ---
# 返回上一级目录（即 Hugo 项目的源代码根目录）
cd ..

# 将源代码的变动（如新写的文章 .md 文件）添加到 Git 暂存区
git add .

# 提交源代码的变动
git commit -m "$MSG"

# 将源代码也推送到远程仓库进行备份
git push origin main

# 打印完成提示
echo "Done!"