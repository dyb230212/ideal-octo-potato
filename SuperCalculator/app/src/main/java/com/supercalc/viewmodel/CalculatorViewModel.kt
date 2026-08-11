package com.supercalc.viewmodel

import android.Manifest
import android.app.Application
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.supercalc.data.ExpressionEvaluator
import com.supercalc.util.Language
import com.supercalc.util.PreferencesManager
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/**
 * 计算器ViewModel
 * 管理计算器状态、偏好持久化与历史记录
 */
class CalculatorViewModel(application: Application) : AndroidViewModel(application) {

    private val evaluator = ExpressionEvaluator()
    private val prefsManager = PreferencesManager(application)

    // UI状态
    private val _expression = MutableStateFlow("")
    val expression: StateFlow<String> = _expression.asStateFlow()

    private val _result = MutableStateFlow("")
    val result: StateFlow<String> = _result.asStateFlow()

    private val _history = MutableStateFlow<List<String>>(emptyList())
    val history: StateFlow<List<String>> = _history.asStateFlow()

    private val _isDarkMode = MutableStateFlow(false)
    val isDarkMode: StateFlow<Boolean> = _isDarkMode.asStateFlow()

    private val _language = MutableStateFlow(Language.ZH)
    val language: StateFlow<Language> = _language.asStateFlow()

    private val _angleMode = MutableStateFlow(ExpressionEvaluator.AngleMode.RADIAN)
    val angleMode: StateFlow<ExpressionEvaluator.AngleMode> = _angleMode.asStateFlow()

    private val _decimalPlaces = MutableStateFlow(6)
    val decimalPlaces: StateFlow<Int> = _decimalPlaces.asStateFlow()

    private val _showError = MutableStateFlow(false)
    val showError: StateFlow<Boolean> = _showError.asStateFlow()

    private val _errorMessage = MutableStateFlow("")
    val errorMessage: StateFlow<String> = _errorMessage.asStateFlow()

    init {
        viewModelScope.launch {
            prefsManager.darkMode.collect { dark ->
                _isDarkMode.value = dark
            }
        }
        viewModelScope.launch {
            prefsManager.language.collect { lang ->
                _language.value = if (lang == "en") Language.EN else Language.ZH
            }
        }
        viewModelScope.launch {
            prefsManager.angleMode.collect { mode ->
                _angleMode.value = if (mode == "degree")
                    ExpressionEvaluator.AngleMode.DEGREE
                else
                    ExpressionEvaluator.AngleMode.RADIAN
                evaluator.angleMode = _angleMode.value
            }
        }
        viewModelScope.launch {
            prefsManager.decimalPlaces.collect { places ->
                _decimalPlaces.value = places
            }
        }
        viewModelScope.launch {
            prefsManager.history.collect { list ->
                _history.value = list
            }
        }
    }

    /**
     * 输入字符
     */
    fun input(char: String) {
        _showError.value = false
        // 简单防护：连续两个操作符时替换（+*/ 重复；负号允许）
        val last = _expression.value.lastOrNull()
        val isOperator = char in "*/+-" || char == "%"
        if (last != null && isOperator && last in "*/+-" && char != "-") {
            _expression.value = _expression.value.dropLast(1) + char
            calculatePreview()
            return
        }
        _expression.value += char
        calculatePreview()
    }

    /**
     * 输入函数
     */
    fun inputFunction(func: String) {
        _showError.value = false
        _expression.value += "$func("
    }

    /**
     * 输入二元函数（带参数占位）
     */
    fun inputBinaryFunction(name: String) {
        _showError.value = false
        _expression.value += "$name(,"
    }

    /**
     * 输入含表达式与两个端点的函数（如定积分）
     */
    fun inputDefint() {
        _showError.value = false
        _expression.value += "defint(,0,1)"
    }

    fun inputSum() {
        _showError.value = false
        _expression.value += "sum(x,1,10)"
    }

    fun inputProd() {
        _showError.value = false
        _expression.value += "prod(x,1,10)"
    }

    fun inputLimit() {
        _showError.value = false
        _expression.value += "limit(,0)"
    }

    fun inputDiff() {
        _showError.value = false
        _expression.value += "diff(,0)"
    }

    /**
     * 退格
     */
    fun backspace() {
        _showError.value = false
        if (_expression.value.isNotEmpty()) {
            val expr = _expression.value
            if (expr.endsWith("(")) {
                val openParenIndex = expr.lastIndexOf('(')
                val beforeParen = expr.substring(0, openParenIndex)
                var funcStart = beforeParen.length
                while (funcStart > 0 && beforeParen[funcStart - 1].isLetter()) {
                    funcStart--
                }
                if (funcStart < beforeParen.length) {
                    _expression.value = beforeParen.substring(0, funcStart)
                    calculatePreview()
                    return
                }
            }
            _expression.value = expr.dropLast(1)
            calculatePreview()
        }
    }

    /**
     * 清空
     */
    fun clear() {
        _expression.value = ""
        _result.value = ""
        _showError.value = false
        _errorMessage.value = ""
    }

    /**
     * 计算结果
     */
    fun calculate() {
        if (_expression.value.isBlank()) return

        try {
            evaluator.angleMode = _angleMode.value
            val value = evaluator.evaluate(_expression.value)
            val formatted = formatResult(value)
            _result.value = formatted
            _showError.value = false

            // 添加到历史并持久化
            val historyItem = "${_expression.value} = $formatted"
            val newHistory = listOf(historyItem) + _history.value.take(49)
            _history.value = newHistory
            viewModelScope.launch {
                prefsManager.saveHistory(newHistory)
            }

        } catch (e: Exception) {
            _showError.value = true
            _errorMessage.value = e.message ?: "计算错误"
        }
    }

    /**
     * 实时预览计算
     */
    private fun calculatePreview() {
        if (_expression.value.isBlank()) {
            _result.value = ""
            return
        }

        try {
            evaluator.angleMode = _angleMode.value
            val value = evaluator.evaluate(_expression.value)
            _result.value = formatResult(value)
            _showError.value = false
        } catch (e: Exception) {
            // 预览时不显示错误
        }
    }

    /**
     * 格式化结果
     */
    fun formatResult(value: Double): String {
        val places = _decimalPlaces.value

        // 处理极端的浮点误差
        val epsilon = 1e-10
        val rounded = kotlin.math.round(value * 1e10) / 1e10

        if (rounded == rounded.toLong().toDouble()) {
            return rounded.toLong().toString()
        }

        // 过大或过小的数用科学计数法
        if (rounded.isFinite() && (kotlin.math.abs(rounded) >= 1e15 || kotlin.math.abs(rounded) < 1e-9 && rounded != 0.0)) {
            return String.format("%.${places}e", rounded)
        }

        val formatted = String.format("%.${places}f", rounded)

        return if (formatted.contains('.')) {
            formatted.trimEnd('0').trimEnd('.')
        } else {
            formatted
        }
    }

    /**
     * 切换角度模式
     */
    fun toggleAngleMode() {
        viewModelScope.launch {
            val newMode = if (_angleMode.value == ExpressionEvaluator.AngleMode.RADIAN) {
                ExpressionEvaluator.AngleMode.DEGREE
            } else {
                ExpressionEvaluator.AngleMode.RADIAN
            }
            _angleMode.value = newMode
            evaluator.angleMode = newMode
            prefsManager.setAngleMode(if (newMode == ExpressionEvaluator.AngleMode.DEGREE) "degree" else "radian")
            calculatePreview()
        }
    }

    /**
     * 切换深色模式
     */
    fun toggleDarkMode() {
        viewModelScope.launch {
            val newMode = !_isDarkMode.value
            _isDarkMode.value = newMode
            prefsManager.setDarkMode(newMode)
        }
    }

    /**
     * 切换语言
     */
    fun toggleLanguage() {
        viewModelScope.launch {
            val newLang = if (_language.value == Language.ZH) Language.EN else Language.ZH
            _language.value = newLang
            prefsManager.setLanguage(newLang.code)
        }
    }

    /**
     * 设置小数位数
     */
    fun setDecimalPlaces(places: Int) {
        viewModelScope.launch {
            _decimalPlaces.value = places
            prefsManager.setDecimalPlaces(places)
            calculatePreview()
        }
    }

    /**
     * 使用结果作为新表达式
     */
    fun useResultAsExpression() {
        if (_result.value.isNotEmpty() && !_showError.value) {
            _expression.value = _result.value
            _result.value = ""
        }
    }

    /**
     * 插入常量
     */
    fun insertConstant(constant: String) {
        _showError.value = false
        _expression.value += constant
        calculatePreview()
    }

    /**
     * 清除历史
     */
    fun clearHistory() {
        _history.value = emptyList()
        viewModelScope.launch {
            prefsManager.saveHistory(emptyList())
        }
    }

    /**
     * 检查是否需要请求存储权限（Android 13 以下保存历史需要）
     * 返回 true 表示已具备或无需请求
     */
    fun hasStoragePermission(): Boolean {
        val context = getApplication<Application>()
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ||
                ContextCompat.checkSelfPermission(
                    context, Manifest.permission.READ_EXTERNAL_STORAGE
                ) == PackageManager.PERMISSION_GRANTED
    }

    /**
     * 计算倒数（用于 1/x 按钮）
     */
    fun reciprocal() {
        val current = _expression.value
        if (current.isBlank()) return
        try {
            evaluator.angleMode = _angleMode.value
            val value = evaluator.evaluate(current)
            _expression.value = "1/($current)"
            _result.value = formatResult(1.0 / value)
            _showError.value = false
        } catch (e: Exception) {
            _showError.value = true
            _errorMessage.value = e.message ?: "计算错误"
        }
    }

    /**
     * 切换正负号（作用于当前表达式整体）
     */
    fun negate() {
        val current = _expression.value
        if (current.isBlank()) return
        _expression.value = if (current.startsWith("-(") && current.endsWith(")")) {
            current.substring(2, current.length - 1)
        } else {
            "-($current)"
        }
        calculatePreview()
    }
}
