# User Instruction Memory

This file records user instructions, preferences, and teachings for reference in future interactions.

## Format

### User Instruction Entry
User instruction entries should follow this format:

[User Instruction Summary]
- Date: [YYYY-MM-DD]
- Context: [Mentioned scenario or time]
- Instructions:
  - [Content of user teaching or instruction, described line by line]

### Project Knowledge Entry
Entries discovered by the Agent during task execution should follow this format:

[Project Knowledge Summary]
- Date: [YYYY-MM-DD]
- Context: Discovered by Agent while performing [specific task description]
- Category: [Operations & Deployment|Build Methods|Testing Methods|Troubleshooting & Debugging|Workflow & Collaboration|Environment Configuration]
- Instructions:
  - [Specific knowledge points, described line by line]

## Deduplication Strategy
- Before adding a new entry, check for similar or identical instructions.
- If a duplicate is found, skip the new entry or merge it with the existing one.
- When merging, update the context or date information.
- This helps avoid redundant entries and keeps the memory file tidy.

## Entries

[Project Knowledge Summary]
- Date: 2026-08-11
- Context: Discovered by Agent while building SuperCalculator (Compose/Kotlin calculator) release APK
- Category: Build Methods
- Instructions:
  - SuperCalculator 项目（/workspace/SuperCalculator）构建命令：`ANDROID_HOME=/opt/android-sdk /opt/gradle-8.5/bin/gradle assembleRelease --no-daemon`；wrapper jar 缺失且 ~/.gradle 仅缓存 Gradle 9.1（与 AGP 8.2 不兼容），必须用 /opt/gradle-8.5
  - app/build.gradle.kts 已配置 `lint { checkReleaseBuilds = false }`，否则 lintVital 任务会尝试下载 kotlin-compiler jar 超时导致构建失败
  - release 签名：storeFile=supercalc-release.jks、alias=supercalc，密码存于 /workspace/SuperCalculator/android-key.properties（chmod 600）；构建产物复制到 /workspace/SuperCalculator-v1.0.0-release.apk
  - 单元测试：`gradle testDebugUnitTest`；核心逻辑冒烟测试在 app/src/test/java/com/supercalc/data/SmokeTest.kt

[Project Knowledge Summary]
- Date: 2026-08-11
- Context: Discovered by Agent while debugging ExpressionEvaluator expression parsing
- Category: Troubleshooting & Debugging
- Instructions:
  - ExpressionEvaluator 解析器不跳过表达式内空格：evaluate 前 normalize 已 remove(" ")，表达式含空格需依赖 normalize
  - mod 关键字边界判定：`expr.getOrNull(pos+3)?.isLetter()`（仅排除字母续写如 model，允许 mod 后跟数字）
  - 定积分/极限等以 "defint(x^2,0,1)" 字符串形式经 evaluateAt 求值；角度模式通过 `ev.angleMode = AngleMode.DEGREE` 切换
