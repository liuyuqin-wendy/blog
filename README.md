# Wendy 的 AI Infra 手记

用 [Hugo](https://gohugo.io/) + [PaperMod](https://github.com/adityatelange/hugo-PaperMod) 搭的个人博客，托管在 Cloudflare Workers（免费）。

**线上地址**：https://wendyinfra.wendyliu202211.workers.dev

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
hugo.toml           站点总配置：标题、菜单、baseURL、评论参数
wrangler.toml       Cloudflare Workers 配置：告诉它静态文件在 public/
layouts/_partials/comments.html   评论组件（Giscus）
assets/css/extended/eye-friendly.css  护眼配色
themes/PaperMod/    主题（已内置，不要改）
static/             图片、favicon 等静态资源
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

## 发布到 Cloudflare Workers

已经部署过一次，日常只需要：

```powershell
git add -A
git commit -m "更新文章"
git push
```

Cloudflare 会自动重新构建并部署，1–2 分钟后线上生效。

### 从零重建的完整步骤

1. 代码推到 GitHub 仓库（本博客用 `liuyuqin-wendy/blog`）
2. 注册 [Cloudflare](https://dash.cloudflare.com/)（免费）
3. **Workers & Pages** → **Create** → 选 **Workers** 标签 → **Connect to Git**
4. 授权 GitHub，选中仓库
5. 填写：

   | 字段 | 值 |
   |---|---|
   | Project name | `wendyinfra`（决定网址前缀） |
   | Build command | `hugo --minify` |
   | Deploy command | `npx wrangler deploy`（保持默认） |

6. 添加构建变量：

   | 变量名 | 值 |
   |---|---|
   | `HUGO_VERSION` | `0.171.1` |

   **这条必须加**。Cloudflare 构建镜像自带的 Hugo 是 0.147.7，而 PaperMod 要求 ≥ 0.158.0，不加一定构建失败。

7. 点 **Deploy**，等 1–2 分钟

仓库根目录的 `wrangler.toml` 告诉 Cloudflare 静态文件在哪：

```toml
name = "wendyinfra"
compatibility_date = "2026-12-07"

[assets]
directory = "./public"
not_found_handling = "404-page"
```

上线地址形如 `https://wendyinfra.<你的子域名>.workers.dev`。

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

## 常见问题

**`git push` 报 `Recv failure: Connection was reset`**

网络直连 GitHub 被重置，给这一次推送挂上代理（不要写进 git 配置，端口会变）：

```powershell
git -c http.proxy=http://127.0.0.1:7897 push
```

端口按你当前 VPN 的实际端口填。

**Cloudflare 构建报 `hugo v0.158.0 or greater is required`**

`HUGO_VERSION` 没配或配错。去 Workers 项目 → **Settings** → **Build** → **Build variables and secrets** 加上 `HUGO_VERSION=0.171.1`，然后 **Retry deployment**（改变量不会自动重建）。

**改了文章但线上没更新**

检查 `git push` 是否成功（`git status` 看有没有未推送的提交），然后去 Cloudflare 的 Deployments 页看最新一次构建状态。

## 常改的东西

| 想改什么 | 改哪里 |
|---|---|
| 站点标题、副标题 | `hugo.toml` 的 `title` / `params.description` |
| 线上域名 | `hugo.toml` 的 `baseURL` |
| 首页那段自我介绍 | `hugo.toml` 的 `[params.homeInfoParams]` |
| 导航菜单 | `hugo.toml` 的 `[[menu.main]]` |
| 关于页 | `content/about.md` |
| 邮箱、GitHub 图标 | `hugo.toml` 的 `[[params.socialIcons]]` |
| 默认配色 | `hugo.toml` 的 `defaultTheme`（`auto` / `light` / `dark`） |
| 护眼颜色 | `assets/css/extended/eye-friendly.css` 里的 rgb 值 |

## 以后想买域名

博客稳定更新之后，花几十块买个 `.com`（`wendyinfra.com` 目前还没被注册）：

1. 在 Cloudflare 或 Namecheap 买域名
2. Workers 项目 → **Settings** → **Domains & Routes** → **Add custom domain**
3. 把 `hugo.toml` 的 `baseURL` 改成新域名，`git push`

不需要迁移站点，旧地址也能继续访问。

## 免费额度

Workers 免费版每天 10 万次请求，个人博客远远用不到；仓库也更到 Git 上，不存在服务器费用。
