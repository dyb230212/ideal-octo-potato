# 保留所有Compose相关类
-keep class androidx.compose.** { *; }
-keep class kotlin.** { *; }
-keep class org.jetbrains.kotlin.** { *; }

# 保留数据类
-keep class com.supercalc.data.** { *; }

# 保留枚举
-keepclassmembers enum * { *; }
