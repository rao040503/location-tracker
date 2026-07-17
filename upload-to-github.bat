@echo off
chcp 65001 >nul
title 一键上传到 GitHub
echo ============================================
echo   一键上传项目到 GitHub
echo ============================================
echo.

echo [1/4] 检查 Git...
where git >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Git 未安装，正在安装...
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo [错误] Git 安装失败
        echo 请手动下载安装: https://git-scm.com/download/win
        pause
        exit /b 1
    )
    echo Git 安装成功！请重新运行此脚本
    pause
    exit /b 0
)
echo Git 已安装
echo.

echo [2/4] 配置 Git 用户...
echo.
set /p GIT_USERNAME="请输入你的 GitHub 用户名: "
set /p GIT_EMAIL="请输入你的 GitHub 邮箱: "
set /p GIT_REPO="请输入仓库名称 (如 location-tracker): "

git config --global user.name "%GIT_USERNAME%"
git config --global user.email "%GIT_EMAIL%"
echo.

echo [3/4] 初始化并上传项目...
cd /d "%~dp0"

if exist ".git" (
    echo 已有 Git 仓库，跳过初始化
) else (
    git init
    echo Git 仓库已初始化
)

echo.
echo 正在添加文件...
git add .

echo.
echo 正在提交...
git commit -m "Initial commit - 位置追踪应用"

echo.
echo 正在连接 GitHub...
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/%GIT_USERNAME%/%GIT_REPO%.git

echo.
echo 正在上传...
echo.
echo ============================================
echo   提示: 如果要求输入密码，请使用 GitHub Token
echo   或者在此之前先创建 Personal Access Token
echo   https://github.com/settings/tokens
echo ============================================
echo.

git push -u origin main

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [错误] 上传失败
    echo.
    echo 可能的原因:
    echo 1. 仓库不存在 - 请先在 GitHub 创建 %GIT_REPO% 仓库
    echo 2. 认证失败 - 需要使用 Token 而不是密码
    echo 3. 网络问题
    echo.
    echo 创建仓库: https://github.com/new
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================
echo   上传成功！
echo ============================================
echo.
echo 现在请访问:
echo https://github.com/%GIT_USERNAME%/%GIT_REPO%/actions
echo.
echo 等待构建完成后，在 Actions 页面下载 APK
echo.
pause
