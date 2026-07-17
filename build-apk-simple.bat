@echo off
title 位置追踪 - 一键构建APK (简化版)
color 0A
chcp 65001 >nul

echo ========================================
echo   位置追踪 APK 构建工具
echo ========================================
echo.

cd /d "%~dp0"

echo [步骤 1/4] 检查 Node.js...
where node >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 Node.js！
    echo.
    echo 请先安装 Node.js LTS 版本:
    echo   1. 访问 https://nodejs.org/
    echo   2. 下载并安装 .msi 版本
    echo   3. 重新运行此脚本
    echo.
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node -v') do echo [OK] Node.js %%v
echo.

echo [步骤 2/4] 安装项目依赖...
if not exist "node_modules" (
    echo 正在安装依赖，请稍候...
    call npm install --registry=https://registry.npmmirror.com
    if errorlevel 1 (
        echo [错误] 依赖安装失败！
        echo 尝试使用淘宝镜像: npm config set registry https://registry.npmmirror.com
        pause
        exit /b 1
    )
) else (
    echo [OK] 依赖已安装
)
echo.

echo [步骤 3/4] 初始化 Android 项目...
if not exist "android" (
    echo 正在初始化 Capacitor 项目...
    call npx cap init "LocationTracker" "com.location.tracker" --web-dir=.
    if errorlevel 1 (
        echo [警告] Capacitor init 可能有警告，继续...
    )
    
    call npx cap add android
    if errorlevel 1 (
        echo [错误] Android 项目创建失败！
        echo 请确保已安装 Android Studio 和 Android SDK
        echo 下载: https://developer.android.com/studio
        pause
        exit /b 1
    )
    echo [OK] Android 项目已创建
) else (
    echo [OK] Android 项目已存在
)
echo.

echo [步骤 4/4] 同步并配置...
call npx cap sync android
if errorlevel 1 (
    echo [警告] Sync 可能有问题，尝试继续...
)

if exist "android\app\src\main\AndroidManifest.xml" (
    copy /y "android-config\AndroidManifest.xml" "android\app\src\main\AndroidManifest.xml" >nul
    echo [OK] AndroidManifest.xml 已更新
)

if not exist "android\app\src\main\res\xml" mkdir "android\app\src\main\res\xml"
if exist "android-config\nnetwork_security_config.xml" (
    copy /y "android-config\network_security_config.xml" "android\app\src\main\res\xml\" >nul
    echo [OK] network_security_config.xml 已更新
) else (
    copy /y "android-config\network_security_config.xml" "android\app\src\main\res\xml\" >nul
    echo [OK] network_security_config.xml 已更新
)
echo.

echo ========================================
echo   配置完成！现在请手动执行:
echo ========================================
echo.
echo   方法 A: 使用 Android Studio (推荐)
echo   -----------------------------------
echo   1. 打开 Android Studio
echo   2. File - Open - 选择 "android" 文件夹
echo   3. 等待 Gradle sync 完成
echo   4. Build - Build Bundle(s) / APK(s) - Build APK(s)
echo   5. APK 位置: android\app\build\outputs\apk\debug\
echo.
echo   方法 B: 使用命令行
echo   -----------------------------------
echo   cd android
echo   gradlew assembleDebug
echo   或
echo   gradlew assembleRelease
echo.
echo   APK 位置: android\app\build\outputs\apk\
echo.
echo ========================================
echo.

pause