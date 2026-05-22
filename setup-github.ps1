#Requires -Version 5.1
<#
.SYNOPSIS
  GitHub 登录与创建远程仓库并推送。

.PARAMETER CreateRepo
  登录后创建 GitHub 远程仓库并 push。

.PARAMETER RepoName
  远程仓库名，默认 my-first-repo。

.PARAMETER Public
  创建公开仓库（默认私有）。

.PARAMETER Private
  创建私有仓库。
#>
param(
    [switch]$CreateRepo,
    [string]$RepoName = "my-first-repo",
    [switch]$Public,
    [switch]$Private
)

$ErrorActionPreference = "Stop"
$gitCmd = "C:\Program Files\Git\cmd"
$ghBin = Join-Path $env:LOCALAPPDATA "Programs\GitHub CLI\bin"
if (Test-Path $gitCmd) { $env:Path = "$gitCmd;C:\Program Files\Git\bin;$ghBin;" + $env:Path }

function Ensure-Git {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Error "未找到 git。请重新打开终端，或确认 Git 已安装。"
    }
}

function Ensure-Gh {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        Write-Error "未找到 gh。请重新打开终端，或重新运行安装步骤。"
    }
}

Ensure-Git
Ensure-Gh

$name = git config --global user.name 2>$null
$email = git config --global user.email 2>$null
if (-not $name -or -not $email) {
    Write-Host ""
    Write-Host "请先配置 Git 身份（只需一次）：" -ForegroundColor Yellow
    Write-Host '  git config --global user.name "你的名字"'
    Write-Host '  git config --global user.email "你的邮箱"'
    Write-Host ""
}

Write-Host "检查 GitHub 登录状态..." -ForegroundColor Cyan
$authOk = $false
try {
    gh auth status 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { $authOk = $true }
} catch { }

if (-not $authOk) {
    Write-Host "尚未登录。将启动 gh auth login（按提示在浏览器完成授权）。" -ForegroundColor Yellow
    gh auth login
}

gh auth status

if (-not $CreateRepo) {
    Write-Host ""
    Write-Host "登录完成。若要创建远程仓库并推送，请运行：" -ForegroundColor Green
    Write-Host "  .\setup-github.ps1 -CreateRepo -RepoName `"$RepoName`" -Public"
    Write-Host "  （私有仓库用 -Private 代替 -Public）"
    exit 0
}

$visibility = if ($Public) { "public" } elseif ($Private) { "private" } else { "private" }

if (-not (Test-Path ".git")) {
    Write-Host "初始化本地 Git 仓库..." -ForegroundColor Cyan
    git init
    git branch -M main
}

if (-not (git status --porcelain 2>$null) -and -not (git log -1 2>$null)) {
    git add .
    git commit -m "Initial commit: GitHub starter repo"
} elseif (git status --porcelain) {
    git add .
    git commit -m "Update before first push to GitHub"
}

Write-Host "在 GitHub 创建仓库: $RepoName ($visibility)..." -ForegroundColor Cyan
gh repo create $RepoName --source=. --remote=origin --push --$visibility

Write-Host ""
Write-Host "完成！仓库地址：" -ForegroundColor Green
gh repo view --web 2>$null
gh repo view --json url -q .url
