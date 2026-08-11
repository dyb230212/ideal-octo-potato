# Termux 编译超级计算器APK 完整指南

## ⚠️ 重要前置说明

Termux 原生环境**不直接支持**完整的 Android SDK 构建链（aapt2、d8、apksigner 等构建工具主要面向 x86/x86_64 架构）。以下提供三种方案，按可行性从高到低排列：

### 方案一：Termux + Proot (推荐，成功率最高)
在 Termux 内通过 proot 运行一个完整的 Linux 发行版（如 Ubuntu），在其中安装完整的 Android SDK 和 JDK 进行编译。

### 方案二：Termux 原生 + ecj + dx
使用 Eclipse Compiler for Java + dx/d8 手动构建，功能受限，不支持 Jetpack Compose。

### 方案三：电脑端编译后传到手机安装
最稳定可靠的方案，适合最终发布。

---

## 方案一：Termux + Proot Ubuntu 环境编译

### 第一步：安装 Termux 基础工具
```bash
pkg update && pkg upgrade -y
pkg install proot-distro wget -y
```

### 第二步：安装 Ubuntu
```bash
proot-distro install ubuntu
```

### 第三步：登录 Ubuntu
```bash
proot-distro login ubuntu
```

### 第四步：在 Ubuntu 内安装依赖
```bash
apt update && apt upgrade -y
apt install openjdk-17-jdk wget unzip git -y
```

### 第五步：安装 Android SDK 命令行工具
```bash
# 创建SDK目录
mkdir -p /opt/android-sdk/cmdline-tools
cd /opt/android-sdk/cmdline-tools

# 下载命令行工具（x86_64版本，ARM需要找对应版本或用qemu模拟）
wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip commandlinetools-linux-11076708_latest.zip
mv cmdline-tools latest

# 设置环境变量
export ANDROID_HOME=/opt/android-sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools
```

### 第六步：安装 SDK 组件
```bash
# 接受所有许可
yes | sdkmanager --licenses

# 安装必要组件
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
```

### 第七步：安装 Gradle
```bash
cd /opt
wget https://services.gradle.org/distributions/gradle-8.5-bin.zip
unzip gradle-8.5-bin.zip
export PATH=$PATH:/opt/gradle-8.5/bin
```

### 第八步：克隆/拷贝项目并编译
```bash
cd /home
# 将项目拷贝到这里（通过 storage 共享目录）
# 假设项目在 /sdcard/Download/SuperCalculator

cp -r /sdcard/Download/SuperCalculator /home/
cd SuperCalculator

# 赋予 gradlew 执行权限
chmod +x gradlew

# 编译 Debug APK
./gradlew assembleDebug

# 编译 Release APK（需要签名）
./gradlew assembleRelease
```

### 第九步：APK 输出位置
```
app/build/outputs/apk/debug/app-debug.apk
app/build/outputs/apk/release/app-release-unsigned.apk
```

### 第十步：安装到手机
```bash
# 退出 proot 回到 Termux
exit

# 拷贝 APK 到手机存储
cp /data/data/com.termux/files/usr/var/lib/proot-distro/installed-rootfs/ubuntu/home/SuperCalculator/app/build/outputs/apk/debug/app-debug.apk /sdcard/Download/

# 安装（需要先安装 termux-api）
pkg install termux-api -y
termux-open /sdcard/Download/app-debug.apk
```

---

## 方案二：Termux 原生环境（简化版，不支持Compose）

### 安装工具链
```bash
pkg update && pkg upgrade -y
pkg install openjdk-17 aapt dx ecj -y
```

### 手动编译步骤（简化版）
```bash
# 1. 编译 Java 源码
ecj -d build/classes -cp $ANDROID_HOME/android.jar src/**/*.java

# 2. 打包 dex
dx --dex --output=classes.dex build/classes

# 3. 打包资源
aapt package -f -M AndroidManifest.xml -S res -I $ANDROID_HOME/android.jar -F app.apk

# 4. 添加 dex 到 apk
aapt add app.apk classes.dex

# 5. 签名（需要 keytool）
keytool -genkey -v -keystore my.keystore -alias mykey -keyalg RSA -keysize 2048 -validity 10000
apksigner sign --ks my.keystore --ks-key-alias mykey app.apk
```

---

## 方案三：电脑端编译（最稳定）

### Windows/Mac/Linux 电脑
1. 安装 Android Studio
2. 导入项目
3. Build -> Build APK(s)
4. 将 APK 传到手机安装

---

## 常见问题排查

### Q1: Gradle 下载慢
```bash
# 配置国内镜像
mkdir -p ~/.gradle
echo 'systemProp.http.proxyHost=mirrors.cloud.tencent.com
systemProp.http.proxyPort=80
systemProp.https.proxyHost=mirrors.cloud.tencent.com
systemProp.https.proxyPort=80' > ~/.gradle/gradle.properties
```

### Q2: 内存不足
```bash
# 在 gradle.properties 中增加
org.gradle.jvmargs=-Xmx1024m -XX:MaxMetaspaceSize=256m
org.gradle.parallel=false
```

### Q3: ARM 架构 SDK 不兼容
- 使用 proot + qemu 用户态模拟 x86_64（速度慢但能跑）
- 或者寻找 ARM 版的 Android SDK 构建工具

### Q4: 编译时 OutOfMemoryError
- 减少 Gradle 内存配置
- 关闭后台其他应用
- 使用 swap 增加虚拟内存

---

## 项目结构说明

```
SuperCalculator/
├── build.gradle.kts          # 项目级构建配置
├── settings.gradle.kts       # 项目设置
├── gradle.properties         # Gradle 属性
├── app/
│   ├── build.gradle.kts      # 模块级构建配置
│   ├── proguard-rules.pro    # 混淆规则
│   └── src/main/
│       ├── AndroidManifest.xml
│       ├── java/com/supercalc/
│       │   ├── MainActivity.kt           # 主入口
│       │   ├── data/
│       │   │   ├── ExpressionEvaluator.kt  # 表达式求值器
│       │   │   ├── UnitConverter.kt        # 单位换算器(100大类)
│       │   │   ├── BaseConverter.kt        # 进制转换器
│       │   │   ├── EquationSolver.kt       # 方程求解器
│       │   │   └── FunctionPlotter.kt      # 函数绘图数据生成
│       │   ├── viewmodel/
│       │   │   └── CalculatorViewModel.kt  # ViewModel
│       │   ├── ui/
│       │   │   ├── theme/                  # 主题
│       │   │   └── screens/                # 各功能屏幕
│       │   └── util/
│       │       └── PreferencesManager.kt   # 偏好设置
│       └── res/
│           ├── values/          # 默认资源(英文)
│           ├── values-zh-rCN/   # 中文资源
│           └── drawable/        # 图片资源
```

---

## 功能清单

### ✅ 已实现
- [x] 普通计算器（加减乘除、百分号、正负号）
- [x] 科学计算器（三角函数、反三角、双曲、对数、指数、阶乘等）
- [x] 角度/弧度切换
- [x] 深浅主题切换
- [x] 实时计算预览
- [x] 计算历史记录
- [x] 100大类单位换算
- [x] 进制转换（2-36进制）
- [x] 解方程（一元一次、一元二次、二元一次方程组）
- [x] 函数图像绘制
- [x] 偏好持久化（DataStore）

### 🚧 可扩展
- [ ] 矩阵运算
- [ ] 复数运算
- [ ] 微积分数值计算
- [ ] 统计运算
- [ ] 更多方程类型
- [ ] 多函数同屏绘图
- [ ] 交点标注
- [ ] 手势缩放平移
```
