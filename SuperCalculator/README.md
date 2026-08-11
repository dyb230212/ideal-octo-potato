# 超级计算器 Super Calculator

一款功能强大的安卓计算器应用，支持普通计算、科学计算、函数绘图、解方程、单位换算、进制转换等功能。

## 功能特性

### 🧮 计算器
- **普通模式**：基础加减乘除、百分号、正负号
- **科学模式**：三角函数、反三角函数、双曲函数、对数、指数、阶乘、开方等
- **角度/弧度**：一键切换角度制和弧度制
- **实时预览**：输入表达式时实时显示计算结果
- **计算历史**：保存历史记录

### 📐 函数绘图
- 支持多种函数：一次、二次、高次、三角、指数、对数等
- 自定义定义域
- 网格线和坐标轴
- 常用函数快捷按钮

### 📝 解方程
- 一元一次方程
- 一元二次方程（含判别式分析、复根）
- 二元一次方程组（克莱姆法则）
- 详细解题步骤

### 🔄 单位换算
- **100大类计量单位**，覆盖：
  - 时空几何类（时间、长度、面积、体积、角度等14种）
  - 力学质量力能类（质量、力、压强、能量、功率等18种）
  - 热学类（温度、热量、热容、熵等9种）
  - 电磁学类（电流、电压、电阻、电容、电感等17种）
  - 光学类（发光强度、光通量、照度等8种）
  - 波动声学类（频率、声压、声级等7种）
  - 化学物质计量类（物质的量、浓度、pH等10种）
  - 天文地理类（大气压、降雨量、风速等7种）
  - 生活工程统计类（流量、转速、油耗等10种）

### 🔢 进制转换
- 支持2-36任意进制互转
- 常用进制快速对照（2/8/10/16进制）
- 位运算支持（与、或、非、异或、移位）

### 🎨 界面
- Material Design 3 设计风格
- 深色/浅色主题切换
- 底部导航栏，一键切换功能
- 响应式布局，适配各种屏幕

## 技术栈

- **语言**：Kotlin
- **UI框架**：Jetpack Compose
- **架构**：MVVM
- **数据持久化**：DataStore Preferences
- **最低SDK**：API 26 (Android 8.0)
- **目标SDK**：API 34 (Android 14)

## 项目结构

```
SuperCalculator/
├── build.gradle.kts          # 项目级构建配置
├── settings.gradle.kts       # 项目设置
├── gradle.properties         # Gradle 属性
├── app/
│   ├── build.gradle.kts      # 模块级构建配置
│   └── src/main/
│       ├── AndroidManifest.xml
│       ├── java/com/supercalc/
│       │   ├── MainActivity.kt           # 主入口
│       │   ├── data/                     # 数据层
│       │   │   ├── ExpressionEvaluator.kt  # 表达式求值器
│       │   │   ├── UnitConverter.kt        # 单位换算器
│       │   │   ├── BaseConverter.kt        # 进制转换器
│       │   │   ├── EquationSolver.kt       # 方程求解器
│       │   │   └── FunctionPlotter.kt      # 函数绘图
│       │   ├── viewmodel/                # ViewModel层
│       │   ├── ui/                       # UI层
│       │   │   ├── theme/                  # 主题
│       │   │   └── screens/                # 各功能屏幕
│       │   └── util/                     # 工具类
│       └── res/                        # 资源
│           ├── values/                   # 默认(英文)
│           ├── values-zh-rCN/            # 中文
│           └── drawable/                 # 图片资源
```

## 编译方法

详见 [TERMUX_BUILD_GUIDE.md](TERMUX_BUILD_GUIDE.md)

### 快速编译（电脑端）
```bash
# Debug 版本
./gradlew assembleDebug

# Release 版本
./gradlew assembleRelease
```

APK 输出路径：
- Debug: `app/build/outputs/apk/debug/app-debug.apk`
- Release: `app/build/outputs/apk/release/app-release-unsigned.apk`

## 数学运算符号支持

### 基础算术
+、-、×、÷、/、±、%、‰

### 三角函数
sin、cos、tan、cot、sec、csc
arcsin、arccos、arctan、arccot、arcsec、arccsc
sinh、cosh、tanh、coth、sech、csch
arsinh、arcosh、artanh

### 对数指数
ln、log、log2、exp、√、^

### 取整与其他
floor、ceil、round、abs、frac、!

## 许可证

MIT License
