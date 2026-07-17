# 📍 位置追踪系统 v2.0 - 好友版

一款**支持跨网络**的实时位置追踪应用。只需注册账号、添加好友，即可随时随地查看好友位置！

## ✨ 核心特性

- **🆔 用户系统**: 注册/登录，保护隐私
- **👥 好友系统**: 搜索用户、发送好友请求
- **🌐 跨网络使用**: 部署到云服务器，全球可用
- **📍 实时定位**: 好友位置实时更新
- **🔒 隐私保护**: 可随时关闭位置分享
- **🆘 SOS求救**: 一键通知所有好友
- **📱 原生APP**: 可打包成APK安装

## 🚀 快速开始

### 步骤一：本地体验（适合测试）

1. **安装 Node.js** (18.x 或更高) - [nodejs.org](https://nodejs.org/)

2. **启动服务**
```bash
# 方式一：双击 start.bat
# 方式二：命令行
cd server
npm install
node index.js
```

3. **打开浏览器**
   - 注册/登录: http://localhost:3000
   - 手机APP: http://手机IP:3000/app (需同一局域网)

### 步骤二：部署到公网（推荐）

#### 方式A：使用云服务器

1. **购买云服务器**（阿里云/腾讯云/AWS，最低配置即可）
2. **安装 Node.js**
```bash
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs
```
3. **上传项目**到服务器
```bash
scp -r /path/to/your/project user@your-server-ip:/var/www/location-tracker
```
4. **安装并启动**
```bash
cd /var/www/location-tracker/server
npm install
# 后台运行
nohup node index.js > server.log 2>&1 &
```
5. **配置域名**（可选）
   - 将域名解析到服务器IP
   - 使用 Nginx 反向代理（见下方）

#### 方式B：内网穿透（快速测试）

使用 ngrok 或 frp 将本地服务暴露到公网：

```bash
# 安装 ngrok
# 访问 https://ngrok.com 注册并下载
ngrok http 3000
# 将获得的公网地址发给好友即可
```

#### Nginx 配置参考

```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### 步骤三：打包Android APP

1. **安装前置环境**
   - Java JDK 17+
   - Android Studio (含 SDK)
   - 执行 `setup-android.bat`

2. **打包APK**
   - 执行 `build-apk.bat`
   - 选择 Debug 或 Release 版本

3. **安装到手机**
   - 数据线连接手机，开启 USB 调试
   - 或直接将 APK 文件传到手机安装

4. **APP 设置**
   - 首次打开需允许定位权限
   - 在设置中填入服务器地址（如 `https://your-domain.com`）

## 📱 使用流程

### 发送方（手机A）
1. 注册账号 `alice123`，设置密码
2. 登录后点击"开始追踪"
3. 在"搜索"页面搜索 `bob456` 发送好友请求

### 接收方（手机B）
1. 注册账号 `bob456`，设置密码
2. 登录后在"好友"页面看到请求
3. 点击"接受"成为好友

### 互相查看
1. 双方都打开APP并点击"开始追踪"
2. 在"地图"页面就能看到彼此的位置！
3. 点击好友头像查看实时位置

## 🔐 安全说明

- 所有密码使用 SHA-256 加密存储
- 只有好友能查看位置
- 可随时关闭位置分享
- 数据仅保存在您的服务器

## 📂 数据存储位置

```
server/data/
├── users.json          # 用户账号
├── friendships.json    # 好友关系
├── tokens.json         # 登录令牌
└── user_locations/     # 每个用户的位置历史
    ├── alice123.json
    └── bob456.json
```

## ❓ 常见问题

**Q: APP连接不上服务器？**
A: 检查服务器地址是否正确，是否已启动，防火墙是否开放端口。

**Q: 后台不定位？**
A: 在手机设置中：
- 允许后台定位权限
- 禁用电池优化
- 锁定APP防止被杀进程
- 某些品牌手机需在自启动管理中允许

**Q: 如何让家人看到我的位置？**
A: 让家人也注册账号，互相添加好友即可。

## 📄 开源协议

MIT License

---

**安全提示**: 本应用仅用于合法目的，请在获取对方同意后再添加好友。
