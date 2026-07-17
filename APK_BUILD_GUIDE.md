# 📱 最简单的 APK 生成方案

如果您的电脑没有安装 Android Studio，可以使用以下**在线工具**快速生成 APK！

## 方案一：使用 WebViewGold (最简单，推荐)

WebViewGold 是一个在线服务，可以将任何网站打包成 APP。

### 步骤：
1. 访问 https://www.webviewgold.com
2. 选择 "Android App"
3. 输入：
   - **Website URL**: 您的服务器地址 (如 `https://your-server.com/app`)
   - **App Name**: 位置追踪
   - **Package Name**: com.location.tracker
   - **Icon**: 上传您的图标 (可选)
4. 付费后下载 APK (约 $29)

**优点**：无需开发环境，5分钟搞定
**缺点**：收费，功能受限

---

## 方案二：使用 GoNative.io (免费试用)

### 步骤：
1. 访问 https://gonative.io
2. 注册免费账号
3. 创建新 APP
4. 填入配置：
```json
{
  "name": "位置追踪",
  "appId": "com.location.tracker",
  "webUrl": "https://your-server.com/app",
  "showFullscreen": true,
  "permissions": ["location", "notifications"]
}
```
5. 下载生成的 APK

**优点**：免费试用
**缺点**：需要注册

---

## 方案三：使用 AI2 Studio (MIT App Inventor)

这是 Google 提供的**完全免费**的可视化 APP 开发平台。

### 步骤：
1. 访问 https://appinventor.mit.edu
2. 使用 Google 账号登录
3. 创建新项目
4. 添加 "Web Viewer" 组件
5. 设置 Web URL 为您的服务器地址
6. 添加 "Location Sensor" 组件
7. 在 Blocks 中添加代码将位置发送到服务器
8. Build - Android App - Download

**优点**：完全免费，无需编码（或少量编码）
**缺点**：功能较基础

---

## 方案四：本地构建 (最专业)

需要安装 Android Studio，详见下方步骤。

### 前置条件检查清单：

- [ ] **Node.js** (v18+): https://nodejs.org/
- [ ] **JDK 17**: https://adoptium.net/
- [ ] **Android Studio**: https://developer.android.com/studio
- [ ] **Android SDK**: 通过 Android Studio 安装
- [ ] **环境变量**:
  - `JAVA_HOME` 指向 JDK 目录
  - `ANDROID_HOME` 指向 SDK 目录
  - `Path` 包含 `%ANDROID_HOME%\platform-tools`

### 快速命令：

```cmd
:: 1. 安装依赖
npm install

:: 2. 初始化 Android (首次)
npx cap init "位置追踪" "com.location.tracker" --web-dir=.
npx cap add android

:: 3. 同步并配置
npx cap sync android
copy android-config\AndroidManifest.xml android\app\src\main\
copy android-config\network_security_config.xml android\app\src\main\res\xml\

:: 4. 用 Android Studio 打开
npx cap open android
:: 然后在 Android Studio 中 Build -> Build APK

:: 或者用命令行
cd android
gradlew assembleDebug
:: APK 在 android\app\build\outputs\apk\debug\
```

---

## 部署服务器 (必须)

无论哪种方案，您都需要一个**公网可访问的服务器**来运行后端。

### 最快方案：Vercel (免费)

```bash
# 1. 安装 Vercel CLI
npm i -g vercel

# 2. 在 server 目录部署
cd server
vercel
```

### 最快方案2：Railway (有免费额度)

1. 访问 https://railway.app
2. 用 GitHub 账号登录
3. 创建新 Project - 从 GitHub 导入
4. 设置启动命令：`node index.js`
5. 获得公网 URL

### 最快方案3：内网穿透 (临时测试)

```bash
# 安装 ngrok
# https://ngrok.com

ngrok http 3000
# 将得到的 https://xxxx.ngrok.io 填入 APP 设置
```

---

## 我的推荐流程

```
1. 使用 Railway / Vercel 部署后端 (免费，5分钟)
2. 使用 GoNative.io 打包 APP (免费试用)
3. 双方下载 APP，填入服务器地址
4. 注册账号，互相添加好友
5. 开始追踪！
```

**总成本：0元**
**总时间：约30分钟**
