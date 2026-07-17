# 位置追踪 APK 构建脚本 - PowerShell 版本
# 如果 .bat 文件不工作，请使用此脚本

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  位置追踪 APK 构建工具 (PowerShell)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 切换到脚本目录
Set-Location $PSScriptRoot

# Step 1: 检查 Node.js
Write-Host "[1/4] 检查 Node.js..." -ForegroundColor Yellow
$nodeFound = $true
try {
    $nodeVersion = node -v 2>&1
    Write-Host "  OK: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "  错误: 未找到 Node.js!" -ForegroundColor Red
    Write-Host "  请从 https://nodejs.org/ 下载安装 LTS 版本"
    $nodeFound = $false
}
if (-not $nodeFound) { Read-Host "按回车退出"; exit 1 }
Write-Host ""

# Step 2: 检查并安装依赖
Write-Host "[2/4] 安装项目依赖..." -ForegroundColor Yellow
if (-not (Test-Path "node_modules")) {
    Write-Host "  正在安装 (使用淘宝镜像加速)..."
    npm install --registry=https://registry.npmmirror.com 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  安装失败，尝试默认源..." -ForegroundColor Yellow
        npm install 2>&1
    }
} else {
    Write-Host "  OK: 依赖已存在" -ForegroundColor Green
}
Write-Host ""

# Step 3: 初始化 Android 项目
Write-Host "[3/4] 检查 Android 项目..." -ForegroundColor Yellow
if (-not (Test-Path "android")) {
    Write-Host "  正在初始化 Capacitor..."
    npx cap init "LocationTracker" "com.location.tracker" --web-dir=. 2>&1
    Write-Host "  正在添加 Android 平台..."
    npx cap add android 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "  =======================================" -ForegroundColor Red
        Write-Host "  初始化失败! 需要安装 Android Studio" -ForegroundColor Red
        Write-Host "  下载: https://developer.android.com/studio" -ForegroundColor Red
        Write-Host "  =======================================" -ForegroundColor Red
        Read-Host "按回车退出"
        exit 1
    }
    Write-Host "  OK: Android 项目已创建" -ForegroundColor Green
} else {
    Write-Host "  OK: Android 项目已存在" -ForegroundColor Green
}
Write-Host ""

# Step 4: 同步和配置
Write-Host "[4/4] 同步配置..." -ForegroundColor Yellow
npx cap sync android 2>&1

# 复制配置文件
if (Test-Path "android\app\src\main\AndroidManifest.xml") {
    Copy-Item -Path "android-config\AndroidManifest.xml" -Destination "android\app\src\main\AndroidManifest.xml" -Force
    Write-Host "  OK: AndroidManifest.xml 已更新" -ForegroundColor Green
}

$resXmlDir = "android\app\src\main\res\xml"
if (-not (Test-Path $resXmlDir)) { New-Item -ItemType Directory -Path $resXmlDir -Force | Out-Null }
if (Test-Path "android-config\network_security_config.xml") {
    Copy-Item -Path "android-config\network_security_config.xml" -Destination $resXmlDir -Force
    Write-Host "  OK: network_security_config.xml 已更新" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  准备完成! 请选择构建方式:" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  A) 使用 Android Studio (推荐新手)" -ForegroundColor Cyan
Write-Host "     File -> Open -> 选择 'android' 文件夹"
Write-Host "     等待同步完成后 Build -> Build APK"
Write-Host ""
Write-Host "  B) 使用命令行 (需要已安装 Java)" -ForegroundColor Cyan
Write-Host "     cd android"
Write-Host "     .\gradlew.bat assembleDebug"
Write-Host "     或 .\gradlew.bat assembleRelease"
Write-Host ""
Write-Host "  APK 输出位置:" -ForegroundColor White
Write-Host "     android\app\build\outputs\apk\debug\app-debug.apk"
Write-Host "     android\app\build\outputs\apk\release\app-release.apk"
Write-Host ""

$choice = Read-Host "选择 (A/B) 或回车退出"
if ($choice -eq "A" -or $choice -eq "a") {
    Write-Host "正在启动 Android Studio..."
    $studioPath = "${env:ProgramFiles}\Android\Android Studio\bin\studio64.exe"
    if (Test-Path $studioPath) {
        Start-Process $studioPath -ArgumentList "`"$PSScriptRoot\android`""
    } else {
        Write-Host "未找到 Android Studio, 请手动打开 android 文件夹"
    }
} elseif ($choice -eq "B" -or $choice -eq "b") {
    Set-Location "android"
    Write-Host "正在构建 Debug APK..."
    .\gradlew.bat assembleDebug
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "  APK 构建成功!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        $apkPath = Join-Path $PSScriptRoot "android\app\build\outputs\apk\debug\app-debug.apk"
        Write-Host "  位置: $apkPath"
        if (Test-Path $apkPath) {
            Write-Host ""
            Write-Host "  正在打开文件夹..."
            explorer.exe (Split-Path $apkPath)
        }
    }
}

Write-Host ""