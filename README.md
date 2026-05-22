# Git + GitHub 入门仓库

本目录用于配合 `setup-github.ps1` 完成 GitHub 注册、登录与首次推送。

## 已在本机安装

- **Git** 2.49（`C:\Program Files\Git`）
- **GitHub CLI (gh)** 2.69（用户目录便携版）

新开终端后可直接使用 `git`、`gh` 命令。若提示找不到命令，请**关闭并重新打开** Cursor 或 PowerShell。

## 快速开始

### 1. 注册 GitHub 账号（浏览器）

1. 打开 https://github.com/signup
2. 使用邮箱注册，按提示完成验证
3. 记住你的 **用户名**（例如 `zhangsan`）

### 2. 配置 Git 身份（只需一次）

在 PowerShell 中执行（把名字和邮箱改成你的）：

```powershell
git config --global user.name "你的名字"
git config --global user.email "你的GitHub注册邮箱"
```

### 3. 登录 GitHub（命令行）

在项目目录运行：

```powershell
cd d:\agent\github-setup
.\setup-github.ps1
```

或手动执行：

```powershell
gh auth login
```

推荐选项：

- GitHub.com
- HTTPS
- Login with a web browser（浏览器授权，最简单）

### 4. 在 GitHub 创建远程仓库并推送

登录成功后：

```powershell
.\setup-github.ps1 -CreateRepo -RepoName "my-first-repo" -Public
```

会把当前目录推送到 `https://github.com/<你的用户名>/my-first-repo`。

## 常用命令

| 操作 | 命令 |
|------|------|
| 查看状态 | `git status` |
| 添加文件 | `git add .` |
| 提交 | `git commit -m "说明"` |
| 推送到 GitHub | `git push` |
| 查看远程 | `git remote -v` |

## 说明

- 私有仓库：把 `-Public` 改成 `-Private`
- 仓库名只能包含字母、数字、连字符和下划线
