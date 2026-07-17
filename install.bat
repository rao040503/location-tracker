@echo off
chcp 65001 >nul
echo ==========================================
echo   位置追踪应用 - 环境自动安装脚本
echo ==========================================
echo.

setlocal enabledelayedexpansion

set "ERROR_LEVEL=0"

echo [1/4] 检查 Node.js...
where node >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] 未检测到 Node.js，请先安装 Node.js
    echo        下载地址: https://nodejs.org/
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node -v') do set "NODE_VERSION=%%v"
echo [OK] Node.js 版本: !NODE_VERSION!
echo.

echo [2/4] 检查 npm...
where npm >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [错误] npm 未安装
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('npm -v') do set "NPM_VERSION=%%v"
echo [OK] npm 版本: !NPM_VERSION!
echo.

echo [3/4] 检查 Java...
where java >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [警告] 未检测到 Java，建议安装 JDK 17
    echo        下载地址: https://adoptium.net/
    echo        继续安装...
) else (
    echo [OK] Java 已安装
)
echo.

echo [4/4] 检查 Android SDK...
if not exist "%LOCALAPPDATA%\Android\Sdk" (
    echo [警告] 未检测到 Android SDK
    echo        请先安装 Android Studio
    echo        下载地址: https://developer.android.com/studio
    echo        继续安装...
) else (
    echo [OK] Android SDK 已安装
)
echo.

echo ==========================================
echo   开始安装项目依赖
echo ==========================================
echo.

cd /d "%~dp0"

echo [1/3] 配置 npm 镜像（加速下载）...
npm config set registry https://registry.npmmirror.com
echo [OK] 已配置淘宝镜像源
echo.

echo [2/3] 安装 npm 依赖...
call npm install
if %ERRORLEVEL% NEQ 0 (
    echo [错误] npm install 失败
    pause
    exit /b 1
)
echo [OK] 依赖安装完成
echo.

echo [3/3] 初始化 Capacitor 项目...
if not exist "android" (
    echo 正在添加 Android 平台...
    call npx cap add android
    if %ERRORLEVEL% NEQ 0 (
        echo [警告] 添加 Android 平台失败，请检查 Android SDK 配置
        echo        您可以手动运行: npx cap add android
    ) else (
        echo [OK] Android 平台添加成功
    )
) else (
    echo [OK] Android 平台已存在，跳过
)
echo.

echo ==========================================
echo   安装完成！
echo ==========================================
echo.
echo 下一步操作:
echo   1. 确保手机已开启 USB 调试并连接电脑
echo   2. 运行以下命令构建并安装到手机:
echo      npm run build
echo.
echo 或者使用 Android Studio 打开项目:
echo      npx cap open android
echo.
pause
endlocal
