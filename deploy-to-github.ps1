# 一键把 Christmas Tree v17.6 部署到 GitHub Pages
# 用法：
#   powershell -ExecutionPolicy Bypass -File .\deploy-to-github.ps1 -RepoName christmas-tree
#   powershell -ExecutionPolicy Bypass -File .\deploy-to-github.ps1 -RepoName christmas-tree -Private

param(
    [string]$RepoName = 'christmas-tree',
    [switch]$Private
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

function Say($msg, $color = 'Gray') { Write-Host $msg -ForegroundColor $color }

# --- 0. 环境检查 ---
foreach ($t in @('git', 'gh')) {
    if (-not (Get-Command $t -ErrorAction SilentlyContinue)) {
        Say "缺少 $t，请先安装后再运行。" 'Red'
        exit 1
    }
}

$authOut = & gh auth status 2>&1 | Out-String
if ($authOut -match 'not logged into') {
    Say 'gh 尚未登录。请先执行：gh auth login' 'Yellow'
    exit 1
}

# --- 1. 本地仓库 ---
if (-not (Test-Path (Join-Path $root '.git'))) {
    & git init -q
    & git branch -M main
    Say '已初始化 git 仓库' 'Green'
}
elseif ((& git rev-parse --abbrev-ref HEAD) -ne 'main') {
    & git branch -M main
}

# 提交身份（只在未配置时补默认值，不覆盖已有配置）
if (-not (& git config user.name))  { & git config user.name  'christmas-tree' }
if (-not (& git config user.email)) { & git config user.email 'christmas-tree@users.noreply.github.com' }

& git add -A
$dirty = & git status --porcelain
if ($dirty) {
    & git commit -q -m 'Christmas Tree v17.6'
    Say '已提交本地改动' 'Green'
}
else {
    Say '没有新改动，跳过提交'
}

# --- 2. 创建远程仓库并推送 ---
$existing = & gh repo view $RepoName --json nameWithOwner -q .nameWithOwner 2>$null
if ($LASTEXITCODE -eq 0 -and $existing) {
    Say "远程仓库已存在：$existing，改为推送" 'Yellow'
    $owner = ($existing -split '/')[0]
    $remote = "https://github.com/$existing.git"
    $hasOrigin = (& git remote) -contains 'origin'
    if ($hasOrigin) { & git remote set-url origin $remote } else { & git remote add origin $remote }
    & git push -u origin main
}
else {
    $flag = if ($Private) { '--private' } else { '--public' }
    & gh repo create $RepoName $flag --source . --remote origin --push
    if ($LASTEXITCODE -ne 0) { Say '创建仓库失败，请检查 gh 权限（需要 repo 权限）。' 'Red'; exit 1 }
    $existing = & gh repo view $RepoName --json nameWithOwner -q .nameWithOwner
}

# --- 3. 开启 GitHub Pages ---
$pagesJson = '{"source":{"branch":"main","path":"/"}}'
$tmpJson = Join-Path $env:TEMP 'gh-pages-source.json'
Set-Content -LiteralPath $tmpJson -Value $pagesJson -Encoding UTF8 -NoNewline

$pagesOut = & gh api -X POST "repos/$existing/pages" --input $tmpJson 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) {
    if ($pagesOut -match 'already exists' -or $pagesOut -match '409') {
        Say 'Pages 已经开启过，跳过'
    }
    else {
        Say "自动开启 Pages 失败，请到仓库 Settings → Pages 手动选择 main 分支 / root 目录。" 'Yellow'
        Say $pagesOut.Trim() 'DarkGray'
    }
}
else {
    Say 'GitHub Pages 已开启（main 分支 / 根目录）' 'Green'
}
Remove-Item $tmpJson -Force -ErrorAction SilentlyContinue

$owner = ($existing -split '/')[0]
$repo  = ($existing -split '/')[1]
$url   = "https://$owner.github.io/$repo/"

Say ''
Say '部署完成，首次构建约需 1 分钟' 'Cyan'
Say "访问地址：$url" 'Cyan'
