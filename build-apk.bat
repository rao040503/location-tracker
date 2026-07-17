@echo off
chcp 65001 >nul
title 位置追踪APK - 构建安装
color 0B

echo ╔══════════════════════════════════════════════╗
echo ║  位置追踪APK构建工具                           ║
echo ║  (首次使用请先运行 setup-android.bat)         ║
echo ╚══════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

echo [检查环境]
echo.

where java >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到Java！请安装JDK 17
    echo 下载地址: https://adoptium.net/
    pause
    exit /b 1
)
for /f "tokens=3" %%v in ('java -version 2^>^&1 ^| findstr /i "version"') do set JAVA_VER=%%~v
echo [OK] Java版本: %JAVA_VER%

where adb >nul 2>&1
if errorlevel 1 (
    echo [警告] 未找到ADB，请安装Android SDK Platform Tools
    echo 下载地址: https://developer.android.com/tools/releases/platform-tools
) else (
    echo [OK] ADB已安装
)

if not exist "%LOCALAPPDATA%\Android\Sdk" (
    echo [错误] 未找到Android SDK！请安装Android Studio
    echo 下载地址: https://developer.android.com/studio
    pause
    exit /b 1
)
echo [OK] Android SDK已安装

echo.
echo [检查项目]
echo.

if not exist "node_modules" (
    echo 未找到依赖，正在安装...
    call npm install
)

if not exist "android" (
    echo 正在初始化Android项目...
    call npx cap init "位置追踪" "com.location.tracker" --web-dir=.
    call npx cap add android
)

echo.
echo [复制配置文件]
echo.

if exist "android\app\src\main\AndroidManifest.xml" (
    copy /y "android-config\AndroidManifest.xml" "android\app\src\main\AndroidManifest.xml" >nul
    echo [OK] AndroidManifest.xml 已更新
)

if not exist "android\app\src\main\res\xml" mkdir "android\app\src\main\res\xml"
copy /y "android-config\network_security_config.xml" "android\app\src\main\res\xml\" >nul
echo [OK] network_security_config.xml 已更新

echo.
echo [同步到Android]
echo.

call npx cap sync android
if errorlevel 1 (
    echo [错误] 同步失败！
    pause
    exit /b 1
)

echo.
echo ╔══════════════════════════════════════════════╗
echo ║  选择构建类型:                                ║
echo ║  1. Debug版本(测试用)                         ║
echo ║  2. Release版本(发布用)                       ║
echo ╚══════════════════════════════════════════════╝
echo.
set /p BUILD_TYPE=请选择 (1/2): 

if "%BUILD_TYPE%"=="2" (
    echo.
    echo [构建Release版本]
    echo.
    cd android
    call gradlew assembleRelease
    cd ..
    
    if exist "android\app\build\outputs\apk\release\app-release.apk" (
        echo.
        echo ╔══════════════════════════════════════════════╗
        echo ║  Release APK构建成功!                        ║
        echo ║  位置: android\app\build\outputs\apk\release\║
        echo ║  文件: app-release.apk                       ║
        echo ╚══════════════════════════════════════════════╝
    ) else (
        echo [错误] 构建失败！请检查错误信息
        pause
        exit /b 1
    )
) else (
    echo.
    echo [构建Debug版本]
    echo.
    cd android
    call gradlew assembleDebug
    cd ..
    
    if exist "android\app\build\outputs\apk\debug\app-debug.apk" (
        echo.
        echo ╔══════════════════════════════════════════════╗
        echo ║  Debug APK构建成功!                          ║
        echo ║  位置: android\app\build\outputs\apk\debug\   ║
        echo ║  文件: app-debug.apk                         ║
        echo ╚══════════════════════════════════════════════╝
    ) else (
        echo [错误] 构建失败！请检查错误信息
        pause
        exit /b 1
    )
)

echo.
echo 是否立即安装到手机？(需要USB连接并开启调试)
echo.
set /p INSTALL=安装到手机? (y/n): 

if "%INSTALL%"=="y" (
    echo.
    echo [安装到手机]
    echo.
    
    if "%BUILD_TYPE%"=="2" (
        adb install -r "android\app\build\outputs\apk\release\app-release.apk"
    ) else (
        adb install -r "android\app\build\outputs\apk\debug\app-debug.apk"
    )
    
    if errorlevel 1 (
        echo [错误] 安装失败！
        echo 请确保手机已通过USB连接并开启USB调试
    ) else (
        echo [成功] 安装完成！请在手机上打开应用
    )
)

echo.
pause