@echo off
chcp 65001 >nul
title 位置追踪系统 - 一键启动
color 0A

echo ╔══════════════════════════════════════════╗
echo ║     位置追踪系统 - 一键启动脚本           ║
echo ║     Version 2.0.0                        ║
echo ╚══════════════════════════════════════════╝
echo.

cd /d "%~dp0"

if not exist "node_modules" (
    echo [1/3] 首次运行，正在安装依赖...
    echo.
    call npm install
    if errorlevel 1 (
        echo.
        echo [错误] 依赖安装失败！
        echo 请检查网络连接或手动运行: npm install
        pause
        exit /b 1
    )
    echo [成功] 依赖安装完成！
    echo.
)

if not exist "server\node_modules" (
    echo [2/3] 正在安装服务器依赖...
    echo.
    cd server
    call npm install
    cd ..
    if errorlevel 1 (
        echo.
        echo [警告] 部分依赖安装失败，尝试继续...
    ) else (
        echo [成功] 服务器依赖安装完成！
        echo.
    )
)

echo [3/3] 正在启动服务器...
echo.

start "位置追踪服务器" cmd /k "node server/index.js"

echo.
echo ╔══════════════════════════════════════════╗
echo ║           启动成功！                       ║
echo ╠══════════════════════════════════════════╣
echo ║  请在手机浏览器中打开:                     ║
echo ║  http://localhost:3000                   ║
echo ║  (同一局域网下使用服务器IP访问)             ║
echo ║                                           ║
echo ║  管理后台:                                 ║
echo ║  http://localhost:3000/admin              ║
echo ║                                           ║
echo ║  查看器(分享链接):                         ║
echo ║  http://localhost:3000/viewer?id=你的ID    ║
echo ║                                           ║
echo ║  构建APK安装包:                            ║
echo ║  运行 build-apk.bat                        ║
echo ╚══════════════════════════════════════════╝
echo.
echo 服务器窗口已打开，请勿关闭该窗口！
echo.
pause