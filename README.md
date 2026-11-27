# Christmas Tree v17.6

一个单文件、零依赖的圣诞树网页：3D 螺旋灯带 + 松针体积点云 + 飘雪 + 顶星，Canvas 2D 手写透视投影，双击 `index.html` 就能看，也能直接托管在 GitHub Pages。

## 两个版本

| 文件 | 风格 |
| --- | --- |
| `index.html` | 彩灯版：深绿树体 + 多色彩灯 + 极光流星 |
| `tiffany.html` | 冰晶版：蒂芙尼蓝白粒子锥体 + 发光缎带 + 星云尘带，点击点亮 |

`index.html` 是仓库根页面（`https://selonn.github.io/christmas-tree/`），冰晶版在 `https://selonn.github.io/christmas-tree/tiffany.html`。想换主页面，把 `tiffany.html` 重命名为 `index.html` 即可。

## 文件

- `index.html` — 彩灯版，全部内容（HTML + CSS + JS 内联，无外部请求）
- `tiffany.html` — 冰晶版，同样单文件零依赖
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

## 特效清单

- 3D 螺旋灯带（5 条，可跑马流动）
- 2100 个松针点构成的锥形体积
- 极光背景（三团缓慢漂移的加色光雾）
- 流星：随机间隔划线而过，带拖尾
- 地面倒影：灯点镜像压在地面，随高度衰减
- 树身摇摆：树底固定、树顶轻摆
- 上升金粉：树体内部飘起的金色微粒
- 点击/触摸光爆：涟漪圆环 + 全场灯瞬间提亮
- 顶星八射线星芒 + 呼吸脉动
- 双层雪花（近处带柔光，制造景深）
- 镜头呼吸微缩放、金色渐变标题、暗角

## 想改点什么

所有参数集中在 `CFG` 对象（`index.html` 里搜索 `const CFG`）：

| 字段 | 含义 |
| --- | --- |
| `lightStrands` / `lightPerStrand` | 灯带条数 / 每条灯点数 |
| `lightTurns` | 灯带绕树圈数 |
| `leafCount` | 松针点数 |
| `baubleCount` | 挂饰数量 |
| `snowCount` / `emberCount` | 雪花 / 上升金粉数量 |
| `spinSpeed` | 自动旋转速度（弧度/毫秒） |
| `waveSpeed` | 跑马灯光波速度 |
| `swayAmount` | 树身摇摆幅度 |
| `meteorMin` / `meteorMax` | 流星间隔（秒） |
| `reflect` | 地面倒影压缩比，设 0 关闭 |

配色改 `PALETTE`（灯色）、`LEAF_COLORS`（松针绿）。标题改 `.hud h1` 里的文字，字号在第 30 行附近。


## 兼容性

现代 Chrome / Edge / Safari / Firefox。DPR 上限锁 2，2100 个松针点 + 320 个灯点，桌面与中端手机均可稳跑 60fps。
