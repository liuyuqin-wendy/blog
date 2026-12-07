# Wendy 的 AI Infra 手记

用 [Hugo](https://gohugo.io/) + [PaperMod](https://github.com/adityatelange/hugo-PaperMod) 搭的个人博客，托管在 Cloudflare Pages（免费）。

- 写文章 = 新建一个 Markdown 文件，`git push` 后自动上线
- 站内搜索已内置，不需要任何后端
- 评论用 Giscus（基于 GitHub Discussions，免费），填好参数即生效

## 目录结构

```
content/
  posts/            文章（每篇一个 .md）
  about.md          关于页
  archives.md       归档页（自动生成列表）
  search.md         搜索页
hugo.toml           站点总配置：标题、菜单、评论参数
layouts/_partials/comments.html   评论组件（Giscus）
themes/PaperMod/    主题（已内置，不要改）
static/             图片等静态资源
public/             构建产物（自动生成，不进仓库）
.tools/             本地 Hugo 可执行文件（不进仓库）
```

## 本地预览

在本目录打开 PowerShell：

```powershell
.\.tools\hugo.exe server
```

浏览器打开 http://localhost:1313 。改文件会实时刷新，`Ctrl+C` 停止。

## 写一篇新文章

```powershell
.\.tools\hugo.exe new posts/my-post.md
```

然后编辑 `content/posts/my-post.md`，把开头 `draft: true` 改成 `false` 就会发布。

也可以直接复制 `content/posts/hello-world.md` 改内容，格式如下：

```markdown
---
title: "文章标题"
date: 2026-12-10
draft: false
tags: ["Kubernetes", "调度"]
categories: ["调度"]
summary: "一句话摘要，会显示在列表页和搜索结果里"
ShowToc: true
---

正文用 Markdown 写。图片放 static/images/ 下，引用写成：
![说明](/images/example.webp)
```

小技巧：

- `tags` 会生成标签页，`categories` 会生成分类页，两者都能用来组织文章
- 图片建议压成 WebP、单张控制在 300KB 以内，加载快很多
- 代码块直接写 ``` 即可，行内代码用反引号

## 发布到 Cloudflare Pages

### 第 1 步：传到 GitHub

1. 注册 [GitHub](https://github.com) 账号
2. 新建一个仓库，名字随意（比如 `blog`），**公开或私有都可以**
3. 把这个目录的所有文件推上去。不想用命令行的话，装 [GitHub Desktop](https://desktop.github.com/)，`Add local repository` 选中本目录，然后 `Publish`

注意：`public/`、`.tools/` 已经在 `.gitignore` 里，不会被推送，这是对的。

### 第 2 步：连接 Cloudflare Pages

1. 注册 [Cloudflare](https://dash.cloudflare.com/) 账号（免费）
2. 控制台左侧 **Workers & Pages** → **Create** → **Pages** → **Connect to Git**
3. 授权 GitHub，选中刚建的仓库
4. 构建配置填：

   | 项目 | 值 |
   |---|---|
   | Framework preset | None |
   | Build command | `hugo --minify` |
   | Build output directory | `public` |

5. 展开 **Environment variables**，加一条：

   | 变量名 | 值 |
   |---|---|
   | `HUGO_VERSION` | `0.171.1` |

   **这条必须加**，否则 Cloudflare 会用自带的旧版 Hugo，构建会失败。

6. 点 **Save and Deploy**，等一两分钟。成功后地址是 `https://<项目名>.pages.dev`，项目名填 `wendyinfra` 就是 `wendyinfra.pages.dev`

以后每次 `git push`，Cloudflare 会自动重新构建部署，不用手动操作。

## 开启评论（可选，5 分钟）

评论用 Giscus，读者用 GitHub 账号登录后留言。步骤：

1. 在 GitHub 新建一个**公开**仓库，专门存评论，比如 `wendyinfra-comments`（内容为空即可）
2. 给这个仓库开启 Discussions：仓库页 **Settings** → **General** → 勾选 **Discussions**
3. 安装 Giscus App：打开 https://github.com/apps/giscus ，点 **Install**，只授权上面那个评论仓库
4. 打开 https://giscus.app/zh-CN ，在「仓库」填 `你的用户名/wendyinfra-comments`，分类选一个（推荐 `Announcements`），页面下方会生成两段配置
5. 把 `data-repo-id` 和 `data-category-id` 的值，填进 `hugo.toml` 里被注释掉的 `[params.giscus]` 段：

   ```toml
   [params.giscus]
     repo = "你的用户名/wendyinfra-comments"
     repoId = "R_xxxxxxxx"          # data-repo-id
     category = "Announcements"
     categoryId = "DIC_xxxxxxxx"    # data-category-id
     mapping = "pathname"
     lang = "zh-CN"
   ```

6. `git push`，部署完成后每篇文章底部就有评论区了

没填之前评论区不会显示，不影响站点其他功能。

## 常改的东西

| 想改什么 | 改哪里 |
|---|---|
| 站点标题、副标题 | `hugo.toml` 的 `title` / `params.description` |
| 首页那段自我介绍 | `hugo.toml` 的 `[params.homeInfoParams]` |
| 导航菜单 | `hugo.toml` 的 `[[menu.main]]` |
| 关于页 | `content/about.md` |
| 邮箱、GitHub 图标 | `hugo.toml` 的 `[[params.socialIcons]]` |
| 默认配色 | `hugo.toml` 的 `defaultTheme`（`auto` / `light` / `dark`） |

## 以后想买域名

博客稳定更新之后，花几十块买个 `.com`（`wendyinfra.com` 目前还没被注册）：

1. 在 Cloudflare 或 Namecheap 买域名
2. Cloudflare Pages 项目 → **Custom domains** → 添加域名，按提示改 DNS
3. 把 `hugo.toml` 里的 `baseURL` 改成新域名，push

不需要迁移站点，旧地址也能继续访问。

## 免费额度

Cloudflare Pages 免费版每月 500 次构建、带宽不限。个人博客一天发三篇也用不完，不用管它。
