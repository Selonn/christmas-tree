# Christmas Tree v17.6

一个单文件、零依赖的圣诞树网页：3D 螺旋灯带 + 松针体积点云 + 飘雪 + 顶星，Canvas 2D 手写透视投影，双击 `index.html` 就能看，也能直接托管在 GitHub Pages。

## 文件

- `index.html` — 全部内容（HTML + CSS + JS 内联，无外部请求）
- `deploy-to-github.ps1` — 一条命令建仓库、推送、开启 GitHub Pages

## 本地打开

直接双击 `index.html`，或：

```powershell
start index.html
```

## 交互

| 操作 | 效果 |
| --- | --- |
| 拖动 | 360° 旋转树体，松手后带惯性 |
| 滚轮 | 缩放（0.62× ~ 1.85×） |
| 静止 | 自动缓慢自转 + 顶星呼吸脉动 |

移动端支持触摸拖动。

## 部署到 GitHub Pages

方式一，用脚本（需要先 `gh auth login`）：

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy-to-github.ps1 -RepoName christmas-tree
```

方式二，纯命令行手动：

```powershell
git init
git add .
git commit -m "Christmas Tree v17.6"
gh repo create christmas-tree --public --source . --remote origin --push
gh api -X POST "repos/{owner}/christmas-tree/pages" --input pages.json
```

方式三，网页上传：在 GitHub 新建仓库 → Add file → Upload files → 拖入 `index.html` → 在 Settings → Pages 里把 Source 设为 `Deploy from a branch`、分支 `main`、目录 `/`。

上线地址：`https://<你的用户名>.github.io/christmas-tree/`

## 想改点什么

- 灯色：`PALETTE` 数组，按 `#rrggbb` 加色
- 灯带圈数：`for (let s = 0; s < 5; s++)` 里的 `5` 与 `t * Math.PI * 2 * 2.15` 里的 `2.15`
- 松针密度：`for (let i = 0; i < 2100; i++)`
- 背景色 / 标题：`layout()` 里的 `bgGrad` 与 `.hud h1` 样式

## 兼容性

现代 Chrome / Edge / Safari / Firefox。DPR 上限锁 2，2100 个松针点 + 320 个灯点，桌面与中端手机均可稳跑 60fps。
