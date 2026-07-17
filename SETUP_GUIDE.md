# 📱 环境搭建完整指南

## 目录
- [步骤一：安装 Node.js](#步骤一安装-nodejs)
- [步骤二：安装 Java JDK](#步骤二安装-java-jdk)
- [步骤三：安装 Android Studio](#步骤三安装-android-studio)
- [步骤四：配置环境变量](#步骤四配置环境变量)
- [步骤五：构建并安装 APK](#步骤五构建并安装-apk)

---

## 步骤一：安装 Node.js

### 下载地址
- 官网：https://nodejs.org/
- **推荐版本**：LTS 长期支持版（v20.x 或 v22.x）

### 安装说明
1. 下载 `.msi` 安装包
2. 双击运行，点击 "Next" 直到完成
3. 安装路径建议默认：`C:\Program Files\nodejs\`

### 验证安装
打开命令行（PowerShell 或 CMD），执行：
```bash
node -v
npm -v
```
应该显示版本号，如 `v20.11.0` 和 `10.2.4`

---

## 步骤二：安装 Java JDK

### 下载地址
- Oracle JDK：https://www.oracle.com/java/technologies/downloads/
- OpenJDK：https://adoptium.net/
- **推荐版本**：JDK 17（Android 开发推荐）

### 安装说明
1. 下载 Windows x64 的 `.msi` 或 `.exe` 安装包
2. 双击运行，安装路径建议：`C:\Program Files\Java\jdk-17\`
3. 安装完成后，同时安装 JRE

### 验证安装
```bash
java -version
javac -version
```
应该显示版本号，如 `17.0.1`

---

## 步骤三：安装 Android Studio

### 下载地址
- 官网：https://developer.android.com/studio
- **推荐版本**：最新稳定版（Hedgehog 或更新）

### 安装说明
1. 下载 `.exe` 安装包（约 1.2 GB）
2. 双击运行，选择标准安装
3. 安装路径建议：`C:\Program Files\Android\Android Studio\`
4. 首次启动会下载 Android SDK，使用默认设置即可

### 配置 SDK
首次启动 Android Studio 后：
1. 选择 "More Actions" → "SDK Manager"
2. 在 "SDK Platforms" 标签页，确保安装了：
   - Android 13 (API 33) - 推荐
   - Android 14 (API 34) - 可选
3. 在 "SDK Tools" 标签页，确保勾选：
   - Android SDK Build-Tools
   - Android SDK Platform-Tools
   - Android SDK Command-line Tools
4. 点击 "Apply" 下载安装

### 验证安装
```bash
# 打开 SDK 的 platform-tools 目录
cd %LOCALAPPDATA%\Android\Sdk\platform-tools
adb version
```
应该显示版本号，如 `Android Debug Bridge version 1.0.41`

---

## 步骤四：配置环境变量

### 方法一：使用安装脚本

项目目录中提供了 `setup-env.bat` 脚本，可以自动配置。

### 方法二：手动配置

1. 按 `Win + S`，搜索 "环境变量"，点击 "编辑系统环境变量"
2. 点击 "环境变量" 按钮
3. 在 "用户变量" 中添加：

| 变量名 | 变量值 |
|--------|--------|
| `ANDROID_HOME` | `%LOCALAPPDATA%\Android\Sdk` |
| `JAVA_HOME` | `C:\Program Files\Java\jdk-17` |

4. 找到 `Path` 变量，点击 "编辑"，添加：
```
%ANDROID_HOME%\platform-tools
%ANDROID_HOME%\cmdline-tools\latest\bin
%JAVA_HOME%\bin
```

5. 点击 "确定" 保存所有窗口
6. **重启命令行窗口**使配置生效

### 验证所有环境
打开新的命令行窗口，执行：
```bash
where node
where npm
where java
where adb
```
每个命令应该显示可执行文件的完整路径。

---

## 步骤五：构建并安装 APK

### 进入项目目录
```bash
cd c:\Users\rzy\Documents\trae_projects\rao
```

### 安装依赖
```bash
npm install
```

### 添加 Android 平台
```bash
npx cap add android
```

### 同步代码到 Android 项目
每次修改 Web 代码后执行：
```bash
npx cap sync android
```

### 构建 APK

#### 方式一：命令行构建（推荐）
```bash
cd android
./gradlew assembleDebug
```
构建完成后，APK 文件在：
```
android\app\build\outputs\apk\debug\app-debug.apk
```

#### 方式二：使用 Android Studio
```bash
npx cap open android
```
Android Studio 会自动打开项目，然后：
1. 点击菜单 "Build" → "Build Bundle(s) / APK(s)" → "Build APK(s)"
2. 等待构建完成，会弹出提示

### 连接手机并安装

#### 1. 开启 USB 调试
1. 手机进入 "设置" → "关于手机"
2. 连续点击 "版本号" 7 次，开启开发者模式
3. 返回设置，进入 "开发者选项"
4. 开启 "USB 调试"

#### 2. 连接手机
1. 用 USB 数据线连接手机和电脑
2. 手机弹出 "允许 USB 调试" 提示，点击 "允许"
3. 验证连接：
```bash
adb devices
```
应该显示设备序列号和 "device" 状态

#### 3. 安装 APK
```bash
adb install -r android\app\build\outputs\apk\debug\app-debug.apk
```

#### 4. 启动应用
- 手机上找到 "位置追踪" 应用图标，点击打开
- 或者使用命令：
```bash
adb shell am start -n com.location.tracker/.MainActivity
```

---

## 常见问题

### Q: npm install 失败，网络超时
**解决方法**：使用国内镜像源
```bash
npm config set registry https://registry.npmmirror.com
```

### Q: Android Studio 下载 SDK 很慢
**解决方法**：配置代理或使用国内镜像
- 在 Android Studio 设置中找到 HTTP Proxy
- 选择 "Manual proxy configuration"
- 输入代理地址（如使用 Clash 等工具）

### Q: gradle 构建失败，下载依赖很慢
**解决方法**：
1. 打开 `android\gradle\wrapper\gradle-wrapper.properties`
2. 将 `distributionUrl` 改为：
```
distributionUrl=https\://mirrors.cloud.tencent.com/gradle/gradle-8.4-bin.zip
```
3. 在 `android\build.gradle` 中添加阿里云镜像：
```groovy
buildscript {
    repositories {
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/public' }
        google()
        mavenCentral()
    }
}
allprojects {
    repositories {
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/public' }
        google()
        mavenCentral()
    }
}
```

### Q: 应用安装后打不开，闪退
**解决方法**：
1. 检查是否授予了位置权限
2. 使用命令查看日志：
```bash
adb logcat -s Capacitor/Console
```

### Q: 后台定位不工作
**解决方法**：
1. 确保开启了 "始终允许" 位置权限
2. 关闭手机的电池优化：设置 → 应用 → 位置追踪 → 电池 → 无限制
3. 有些厂商手机需要在 "自启动管理" 中允许应用后台运行

---

## 下一步

完成环境搭建后，请查看 [BUILD_APK.md](BUILD_APK.md) 了解详细的构建配置。
