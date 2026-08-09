# 在 Hugo 文章中添加配图

你的 `cleanwhite` 主题支持多种配图方式。下面按**头图**和**正文配图**分别说明。

## 一、图片放哪里

推荐放在 `static/img/` 目录下。这样文章里可以直接用 `/img/xxx.jpg` 引用。

例如：

```text
D:\my-blog
├── static
│   └── img
│       └── zzz-screenshot.jpg
└── content
    └── post
        └── 绝区零2.x剧情评析.md
```

> 如果图片较多，也可以按文章分类放在 `static/img/post-name/` 下。

## 二、文章顶部头图

在文章 frontmatter 中设置 `image` 字段：

```markdown
---
title:       "绝区零2.x剧情评析"
subtitle:    ""
description: "站在3.0版本伊始，回望过去一整年剧情的波澜起伏"
date:        2026-08-08
author:      "Junction"
image:       "/img/zzz-screenshot.jpg"
tags:        ["绝区零"]
categories:  ["随笔"]
---
```

这样文章页顶部的 `header.intro-header` 背景就会变成这张图片。

## 三、正文内配图

### 方式 1：普通 Markdown 图片（最简单）

```markdown
![角色截图](/img/zzz-character.jpg)
```

主题已经配置了 `_markup/render-image.html`，会自动把带 title 的图片包成 `<figure>` 并显示图注。如果要加图注，可以写：

```markdown
![角色截图](/img/zzz-character.jpg "这是角色截图的说明文字")
```

### 方式 2：画廊（多张图片排版）

主题自带 `gallery` shortcode，适合放一组截图：

```markdown
{{< gallery dir="/img/zzz-gallery/" >}}
```

要求：把图片放在 `static/img/zzz-gallery/` 目录下。

也可以用 `figure` 手动组合：

```markdown
{{< gallery >}}
  {{< figure src="/img/zzz-1.jpg" caption="图1" >}}
  {{< figure src="/img/zzz-2.jpg" caption="图2" >}}
{{< /gallery >}}
```

### 方式 3：单张带懒加载的图（高级）

主题有 `post-image` shortcode，会把图片做成响应式并懒加载。用法是图片作为页面资源（page bundle）时使用，例如：

```text
content/post/绝区零2.x剧情评析/
├── index.md
└── screenshot.jpg
```

然后在 `index.md` 中：

```markdown
{{< post-image alt="游戏截图" width="100%" lightbox="true" >}}
screenshot.jpg
{{< /post-image >}}
```

> 这个方式需要把文章从单文件改成 **page bundle**（文件夹 + index.md），适合图片很多或需要 Hugo 图片处理的场景。

## 四、推荐 workflow

对于一般文章，这样最简单：

1. 把图片复制到 `static/img/`
2. 头图在 frontmatter 里设置 `image: "/img/xxx.jpg"`
3. 正文里用 Markdown 插入 `![说明](/img/xxx.jpg)`
4. 运行 `hugo server` 本地预览效果

## 五、注意事项

- 图片文件名建议用英文、数字、短横线，避免空格和中文，减少 URL 编码问题。
- 头图路径是相对站点根目录的，所以必须以 `/img/` 开头，不是相对文章路径。
- 如果图片太大，建议压缩或转成 WebP，提升加载速度。
