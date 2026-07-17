@echo off
chcp 65001 >nul
title 位置追踪 - Android开发环境设置
color 0B

echo ╔══════════════════════════════════════════════════╗
echo ║  位置追踪 - Android开发环境自动设置               ║
echo ╚══════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

echo [1/5] 检查Node.js...
where node >nul 2>&1
if errorlevel 1 (
    echo [错误] 未检测到Node.js！
    echo 请先从 https://nodejs.org/ 下载并安装
    echo 推荐版本: Node.js 18.x 或更高
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node -v') do echo [OK] Node.js %%v
echo.

echo [2/5] 检查Java...
where java >nul 2>&1
if errorlevel 1 (
    echo [警告] 未检测到Java！
    echo 请从 https://adoptium.net/ 下载并安装 JDK 17
    echo 正在继续...
) else (
    for /f "tokens=3" %%v in ('java -version 2^>^&1 ^| findstr /i "version"') do echo [OK] Java %%v
)
echo.

echo [3/5] 检查Android SDK...
if not exist "%LOCALAPPDATA%\Android\Sdk" (
    echo [警告] 未检测到Android SDK！
    echo 请从 https://developer.android.com/studio 下载并安装 Android Studio
    echo 安装后打开 Android Studio 完成初始设置
    echo 然后重新运行此脚本
    pause
    exit /b 1
)
echo [OK] Android SDK 已安装
echo.

echo [4/5] 设置环境变量...
echo.

if not exist "%USERPROFILE%\.android" mkdir "%USERPROFILE%\.android"

if not exist "%USERPROFILE%\.android\local.properties" (
    echo sdk.dir=%LOCALAPPDATA:\=\\%Android\Sdk > "%USERPROFILE%\.android\local.properties"
    echo [OK] local.properties 已创建
)

set ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk
set ANDROID_SDK_ROOT=%LOCALAPPDATA%\Android\Sdk

echo [OK] 环境变量已设置
echo ANDROID_HOME=%ANDROID_HOME%
echo.

echo [5/5] 安装项目依赖...
echo.

if not exist "node_modules" (
    call npm install
    if errorlevel 1 (
        echo [错误] npm install 失败！
        echo 请检查网络连接
        pause
        exit /b 1
    )
)

if not exist "server\node_modules" (
    cd server
    call npm install
    cd ..
)

echo.
echo ╔══════════════════════════════════════════════════╗
echo ║  设置完成！                                       ║
echo ╠══════════════════════════════════════════════════╣
echo ║  下一步：                                         ║
echo ║                                                   ║
echo ║  1. 运行 start.bat 启动服务器                     ║
echo ║  2. 运行 build-apk.bat 构建APK                     ║
echo ║                                                   ║
echo ╚══════════════════════════════════════════════════╝
echo.
pause