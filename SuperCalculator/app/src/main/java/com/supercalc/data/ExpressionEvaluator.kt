package com.supercalc.data

import kotlin.math.*

/**
 * 表达式求值器
 * 支持基础算术、三角/反三角/双曲函数、对数指数、取整、组合计数、数论、
 * 求和累乘、定积分、极限、逻辑运算等
 */
class ExpressionEvaluator {

    enum class AngleMode { RADIAN, DEGREE }

    var angleMode: AngleMode = AngleMode.RADIAN

    private var pos = 0
    private var expr = ""

    /**
     * 计算表达式的值
     */
    fun evaluate(expression: String): Double {
        pos = 0
        expr = normalize(expression)
        val result = parseExpression()
        if (pos < expr.length) {
            throw IllegalArgumentException("Unexpected character at position $pos")
        }
        return result
    }

    /**
     * 在指定变量值下求值（用于绘图、定积分、求和等）
     */
    fun evaluateAt(expression: String, varName: String, value: Double): Double {
        val replaced = expression.replace(
            "(?<![a-zA-Z])$varName(?![a-zA-Z])".toRegex(),
            "($value)"
        )
        return evaluate(replaced)
    }

    private fun normalize(s: String): String {
        var r = s
        r = r.replace(" ", "")
        r = r.replace("×", "*").replace("÷", "/").replace("−", "-")
        r = r.replace("π", "PI")
        // 仅替换独立字母 e 为自然常数 E，避免破坏 exp/sec/sech 等函数名
        r = r.replace("(?<![a-zA-Z])e(?![a-zA-Z])".toRegex(), "E")
        r = r.replace("√", "sqrt")
        r = r.replace("‰", "/1000")
        r = r.replace("%", "/100")
        r = r.replace("∓", "-")
        r = r.replace("²", "^2").replace("³", "^3")
        return r
    }

    private fun parseExpression(): Double {
        var result = parseTerm()
        while (pos < expr.length) {
            when (expr[pos]) {
                '+' -> { pos++; result += parseTerm() }
                '-' -> { pos++; result -= parseTerm() }
                else -> break
            }
        }
        return result
    }

    private fun parseTerm(): Double {
        var result = parseFactor()
        while (pos < expr.length) {
            // 关键字 mod 取模
            if (expr.startsWith("mod", pos) &&
                !(expr.getOrNull(pos + 3)?.isLetter() == true)
            ) {
                pos += 3
                result %= parseFactor()
                continue
            }
            when (expr[pos]) {
                '*' -> { pos++; result *= parseFactor() }
                '/' -> { pos++; result /= parseFactor() }
                else -> break
            }
        }
        return result
    }

    private fun parseFactor(): Double {
        // 处理一元正负号
        if (pos < expr.length && expr[pos] == '+') {
            pos++
            return parseFactor()
        }
        if (pos < expr.length && expr[pos] == '-') {
            pos++
            return -parseFactor()
        }

        var result = parsePower()

        // 处理后缀阶乘
        while (pos < expr.length && expr[pos] == '!') {
            pos++
            if (pos < expr.length && expr[pos] == '!') {
                // 双感叹号仍按阶乘处理（重复阶乘罕见，避免误读）
                pos++
            }
            result = factorial(result)
        }

        return result
    }

    private fun parsePower(): Double {
        val base = parsePrimary()
        if (pos < expr.length && expr[pos] == '^') {
            pos++
            val exponent = parseFactor()
            return base.pow(exponent)
        }
        return base
    }

    private fun parsePrimary(): Double {
        // 跳过空格
        while (pos < expr.length && expr[pos] == ' ') pos++

        if (pos >= expr.length) throw IllegalArgumentException("Unexpected end of expression")

        // 括号
        if (expr[pos] == '(') {
            pos++
            val result = parseExpression()
            if (pos < expr.length && expr[pos] == ')') {
                pos++
            }
            return result
        }

        // 数字（含科学计数法）
        if (expr[pos].isDigit() || expr[pos] == '.') {
            return parseNumber()
        }

        // 常量
        if (expr.startsWith("PI", pos)) {
            pos += 2
            return PI
        }
        if (expr.startsWith("E", pos)) {
            pos += 1
            return E
        }

        return parseFunction()
    }

    private fun parseNumber(): Double {
        val start = pos
        while (pos < expr.length && (expr[pos].isDigit() || expr[pos] == '.')) {
            pos++
        }
        // 科学计数法 1e5
        if (pos < expr.length && (expr[pos] == 'e' || expr[pos] == 'E')) {
            val lookahead = pos + 1
            if (lookahead < expr.length &&
                (expr[lookahead].isDigit() || expr[lookahead] == '+' || expr[lookahead] == '-')
            ) {
                pos = lookahead
                if (expr[pos] == '+' || expr[pos] == '-') pos++
                while (pos < expr.length && expr[pos].isDigit()) pos++
            }
        }
        return expr.substring(start, pos).toDouble()
    }

    private fun parseFunction(): Double {
        val start = pos
        while (pos < expr.length && expr[pos].isLetter()) {
            pos++
        }
        val funcName = expr.substring(start, pos).lowercase()

        // 函数必须跟括号
        if (pos < expr.length && expr[pos] == '(') {
            pos++
            val args = mutableListOf<String>()
            val cur = StringBuilder()
            var depth = 0
            while (pos < expr.length) {
                val c = expr[pos]
                if (c == '(') depth++
                if (c == ')') {
                    if (depth == 0) break
                    depth--
                }
                if (c == ',' && depth == 0) {
                    args.add(cur.toString().trim())
                    cur.clear()
                    pos++
                    continue
                }
                cur.append(c)
                pos++
            }
            if (cur.isNotBlank()) args.add(cur.toString().trim())
            if (pos < expr.length && expr[pos] == ')') pos++
            return applyFunction(funcName, args)
        }

        throw IllegalArgumentException("Unknown function or variable: $funcName")
    }

    /**
     * 解析一段子表达式（用于函数参数）
     */
    private fun parseSubExpression(text: String): Double {
        if (text.isBlank()) throw IllegalArgumentException("Empty argument")
        val savedExpr = expr
        val savedPos = pos
        try {
            expr = text
            pos = 0
            return parseExpression()
        } finally {
            expr = savedExpr
            pos = savedPos
        }
    }

    private fun toRadians(x: Double): Double {
        return if (angleMode == AngleMode.DEGREE) Math.toRadians(x) else x
    }

    private fun fromRadians(x: Double): Double {
        return if (angleMode == AngleMode.DEGREE) Math.toDegrees(x) else x
    }

    private fun applyFunction(func: String, argTexts: List<String>): Double {
        if (argTexts.isEmpty()) throw IllegalArgumentException("Function $func requires arguments")

        // ===== 需要表达式参数的函数 =====
        when (func) {
            "defint", "integral" -> {
                requireArgs(func, argTexts, 3)
                val a = parseSubExpression(argTexts[1])
                val b = parseSubExpression(argTexts[2])
                return numericIntegral(argTexts[0], a, b)
            }
            "limit", "lim" -> {
                requireArgs(func, argTexts, 2)
                val x0 = parseSubExpression(argTexts[1])
                return numericLimit(argTexts[0], x0)
            }
            "sum", "sumx" -> {
                requireArgs(func, argTexts, 3)
                val from = parseSubExpression(argTexts[1])
                val to = parseSubExpression(argTexts[2])
                return numericSum(argTexts[0], from.toLong(), to.toLong())
            }
            "prod", "prodx" -> {
                requireArgs(func, argTexts, 3)
                val from = parseSubExpression(argTexts[1])
                val to = parseSubExpression(argTexts[2])
                return numericProd(argTexts[0], from.toLong(), to.toLong())
            }
            "diff", "d", "ddx" -> {
                requireArgs(func, argTexts, 2)
                val x0 = parseSubExpression(argTexts[1])
                return numericDiff(argTexts[0], x0)
            }
        }

        // ===== 数值参数函数 =====
        val args = argTexts.map { parseSubExpression(it) }
        val arg = args[0]

        return when (func) {
            // 三角函数
            "sin" -> sin(toRadians(arg))
            "cos" -> cos(toRadians(arg))
            "tan" -> tan(toRadians(arg))
            "cot" -> 1.0 / tan(toRadians(arg))
            "sec" -> 1.0 / cos(toRadians(arg))
            "csc" -> 1.0 / sin(toRadians(arg))
            // 反三角函数
            "arcsin", "asin" -> fromRadians(asin(arg))
            "arccos", "acos" -> fromRadians(acos(arg))
            "arctan", "atan" -> fromRadians(atan(arg))
            "arccot", "acot" -> fromRadians(PI / 2 - atan(arg))
            "arcsec", "asec" -> fromRadians(acos(1.0 / arg))
            "arccsc", "acsc" -> fromRadians(asin(1.0 / arg))
            // 双曲函数
            "sinh" -> sinh(arg)
            "cosh" -> cosh(arg)
            "tanh" -> tanh(arg)
            "coth" -> 1.0 / tanh(arg)
            "sech" -> 1.0 / cosh(arg)
            "csch" -> 1.0 / sinh(arg)
            // 反双曲函数
            "arsinh", "asinh" -> asinh(arg)
            "arcosh", "acosh" -> acosh(arg)
            "artanh", "atanh" -> atanh(arg)
            // 对数指数
            "ln", "loge" -> ln(arg)
            "log", "log10" -> log10(arg)
            "log2" -> log2(arg)
            "exp" -> exp(arg)
            "sqrt" -> sqrt(arg)
            "cbrt" -> cbrt(arg)
            // 取整
            "abs" -> abs(arg)
            "floor" -> floor(arg)
            "ceil" -> ceil(arg)
            "round" -> round(arg)
            "sign" -> sign(arg)
            "frac" -> arg - floor(arg)
            // 通用
            "re" -> arg
            "im" -> 0.0
            "conj" -> arg
            "argz" -> if (arg > 0) 0.0 else PI
            "modulus", "modz" -> abs(arg)
            "fact", "factorial" -> factorial(arg)
            "subfact", "subfactorial" -> subfactorial(arg.toInt()).toDouble()
            // 二元及以上函数
            "logb", "logbase" -> {
                requireArgs(func, argTexts, 2)
                val base = args[0]
                val x = args[1]
                ln(x) / ln(base)
            }
            "nroot" -> {
                requireArgs(func, argTexts, 2)
                val n = args[0]
                val x = args[1]
                if (x < 0 && n % 2 == 1.0) -(-x).pow(1.0 / n) else x.pow(1.0 / n)
            }
            "pow" -> {
                requireArgs(func, argTexts, 2)
                args[0].pow(args[1])
            }
            "gcd" -> {
                requireArgs(func, argTexts, 2)
                gcd(args[0].toLong(), args[1].toLong()).toDouble()
            }
            "lcm" -> {
                requireArgs(func, argTexts, 2)
                lcm(args[0].toLong(), args[1].toLong()).toDouble()
            }
            "phi", "eulerphi" -> eulerPhi(arg.toLong()).toDouble()
            "c", "comb", "combination" -> {
                requireArgs(func, argTexts, 2)
                combination(args[0].toInt(), args[1].toInt()).toDouble()
            }
            "p", "perm", "permutation" -> {
                requireArgs(func, argTexts, 2)
                permutation(args[0].toInt(), args[1].toInt()).toDouble()
            }
            // 逻辑运算（Long 位运算）
            "and", "logicaland" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) and (args[1].toLong())).toDouble()
            }
            "or", "logicalor" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) or (args[1].toLong())).toDouble()
            }
            "xor" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) xor (args[1].toLong())).toDouble()
            }
            "not" -> {
                ((args[0].toLong()).inv()).toDouble()
            }
            "impl", "imply" -> {
                requireArgs(func, argTexts, 2)
                (((args[0].toLong()).inv()) or (args[1].toLong())).toDouble()
            }
            "iff" -> {
                requireArgs(func, argTexts, 2)
                (((args[0].toLong()) xor (args[1].toLong())).inv() and 1L).toDouble()
            }
            "nand" -> {
                requireArgs(func, argTexts, 2)
                (((args[0].toLong()) and (args[1].toLong())).inv() and 1L).toDouble()
            }
            "nor" -> {
                requireArgs(func, argTexts, 2)
                (((args[0].toLong()) or (args[1].toLong())).inv() and 1L).toDouble()
            }
            // 集合运算（用位掩码模拟）
            "setinter" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) and (args[1].toLong())).toDouble()
            }
            "setunion" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) or (args[1].toLong())).toDouble()
            }
            "setdiff" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) and (args[1].toLong()).inv()).toDouble()
            }
            "setsym" -> {
                requireArgs(func, argTexts, 2)
                ((args[0].toLong()) xor (args[1].toLong())).toDouble()
            }
            else -> throw IllegalArgumentException("Unknown function: $func")
        }
    }

    private fun requireArgs(func: String, args: List<String>, n: Int) {
        if (args.size < n) {
            throw IllegalArgumentException("Function $func requires $n arguments, got ${args.size}")
        }
    }

    // ===== 数值方法 =====

    private fun numericIntegral(fx: String, a: Double, b: Double): Double {
        val n = 1000
        val h = (b - a) / n
        var sum = (evaluateAt(fx, "x", a) + evaluateAt(fx, "x", b)) / 2.0
        for (i in 1 until n) {
            sum += evaluateAt(fx, "x", a + i * h)
        }
        return sum * h
    }

    private fun numericLimit(fx: String, x0: Double): Double {
        val h = 1e-6
        val right = evaluateAt(fx, "x", x0 + h)
        val left = evaluateAt(fx, "x", x0 - h)
        return (right + left) / 2.0
    }

    private fun numericSum(fx: String, from: Long, to: Long): Double {
        var sum = 0.0
        for (n in from..to) {
            sum += evaluateAt(fx, "x", n.toDouble())
        }
        return sum
    }

    private fun numericProd(fx: String, from: Long, to: Long): Double {
        var prod = 1.0
        for (n in from..to) {
            prod *= evaluateAt(fx, "x", n.toDouble())
        }
        return prod
    }

    private fun numericDiff(fx: String, x0: Double): Double {
        val h = 1e-6
        return (evaluateAt(fx, "x", x0 + h) - evaluateAt(fx, "x", x0 - h)) / (2 * h)
    }

    /**
     * 阶乘（Double 精度，支持到 170!）
     */
    private fun factorial(x: Double): Double {
        if (x < 0) throw IllegalArgumentException("Factorial of negative number")
        if (x != floor(x)) throw IllegalArgumentException("Factorial requires integer")
        val n = x.toInt()
        if (n > 170) throw IllegalArgumentException("Factorial too large")
        var result = 1.0
        for (i in 2..n) {
            result *= i
        }
        return result
    }

    /**
     * 亚阶乘 !n = n! * Σ(-1)^k/k!
     */
    fun subfactorial(n: Int): Long {
        if (n < 0) throw IllegalArgumentException("Subfactorial of negative number")
        if (n <= 1) return 0
        var derange = 0.0
        for (k in 0..n) {
            derange += (if (k % 2 == 0) 1.0 else -1.0) / factorial(k.toDouble())
        }
        return (factorial(n.toDouble()) * derange).toLong()
    }

    /**
     * 组合数 C(n, k)
     */
    fun combination(n: Int, k: Int): Long {
        if (k < 0 || k > n) return 0
        if (k == 0 || k == n) return 1
        val k2 = minOf(k, n - k)
        var result = 1L
        for (i in 1..k2) {
            result = result * (n - k2 + i) / i
        }
        return result
    }

    /**
     * 排列数 P(n, k)
     */
    fun permutation(n: Int, k: Int): Long {
        if (k < 0 || k > n) return 0
        var result = 1L
        for (i in 0 until k) {
            result *= (n - i)
        }
        return result
    }

    /**
     * 最大公约数
     */
    fun gcd(a: Long, b: Long): Long {
        var x = abs(a)
        var y = abs(b)
        while (y != 0L) {
            val temp = y
            y = x % y
            x = temp
        }
        return x
    }

    /**
     * 最小公倍数
     */
    fun lcm(a: Long, b: Long): Long {
        if (a == 0L || b == 0L) return 0
        return abs(a * b) / gcd(a, b)
    }

    /**
     * 欧拉函数
     */
    fun eulerPhi(n: Long): Long {
        var result = n
        var num = n
        var p = 2L
        while (p * p <= num) {
            if (num % p == 0L) {
                while (num % p == 0L) {
                    num /= p
                }
                result -= result / p
            }
            p++
        }
        if (num > 1) {
            result -= result / num
        }
        return result
    }
}
