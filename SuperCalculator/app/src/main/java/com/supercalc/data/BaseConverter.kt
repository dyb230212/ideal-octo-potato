package com.supercalc.data

/**
 * 进制转换器
 * 支持任意进制之间的转换，包括整数和小数部分
 */
class BaseConverter {
    
    private val digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    
    /**
     * 将任意进制字符串转换为十进制
     */
    fun toDecimal(number: String, base: Int): Double {
        if (base < 2 || base > 36) {
            throw IllegalArgumentException("Base must be between 2 and 36")
        }
        
        val upperNumber = number.uppercase().trim()
        val isNegative = upperNumber.startsWith("-")
        val absNumber = if (isNegative) upperNumber.substring(1) else upperNumber
        
        // 分离整数和小数部分
        val parts = absNumber.split(".")
        val intPart = parts[0]
        val fracPart = if (parts.size > 1) parts[1] else ""
        
        // 整数部分
        var intValue = 0L
        for (c in intPart) {
            val digit = digitToInt(c)
            if (digit >= base) {
                throw IllegalArgumentException("Invalid digit '$c' for base $base")
            }
            intValue = intValue * base + digit
        }
        
        // 小数部分
        var fracValue = 0.0
        var fracBase = 1.0
        for (c in fracPart) {
            val digit = digitToInt(c)
            if (digit >= base) {
                throw IllegalArgumentException("Invalid digit '$c' for base $base")
            }
            fracBase /= base
            fracValue += digit * fracBase
        }
        
        val result = intValue + fracValue
        return if (isNegative) -result else result
    }
    
    /**
     * 将十进制转换为任意进制
     */
    fun fromDecimal(decimal: Double, base: Int, precision: Int = 10): String {
        if (base < 2 || base > 36) {
            throw IllegalArgumentException("Base must be between 2 and 36")
        }
        
        if (decimal == 0.0) return "0"
        
        val isNegative = decimal < 0
        val absDecimal = Math.abs(decimal)
        
        // 整数部分
        var intPart = absDecimal.toLong()
        val intStr = StringBuilder()
        
        if (intPart == 0L) {
            intStr.append("0")
        } else {
            while (intPart > 0) {
                val remainder = (intPart % base).toInt()
                intStr.insert(0, intToDigit(remainder))
                intPart /= base
            }
        }
        
        // 小数部分
        val fracPart = absDecimal - absDecimal.toLong()
        val fracStr = StringBuilder()
        
        if (fracPart > 0 && precision > 0) {
            fracStr.append(".")
            var frac = fracPart
            var count = 0
            while (frac > 0 && count < precision) {
                frac *= base
                val digit = frac.toInt()
                fracStr.append(intToDigit(digit))
                frac -= digit
                count++
            }
        }
        
        val result = intStr.toString() + fracStr.toString()
        return if (isNegative) "-$result" else result
    }
    
    /**
     * 任意进制之间的转换
     */
    fun convert(number: String, fromBase: Int, toBase: Int, precision: Int = 10): String {
        val decimal = toDecimal(number, fromBase)
        return fromDecimal(decimal, toBase, precision)
    }
    
    /**
     * 字符转数字
     */
    private fun digitToInt(c: Char): Int {
        return when {
            c in '0'..'9' -> c - '0'
            c in 'A'..'Z' -> c - 'A' + 10
            else -> throw IllegalArgumentException("Invalid digit: $c")
        }
    }
    
    /**
     * 数字转字符
     */
    private fun intToDigit(n: Int): Char {
        if (n < 0 || n >= digits.length) {
            throw IllegalArgumentException("Invalid digit value: $n")
        }
        return digits[n]
    }
    
    /**
     * 二进制补码表示
     */
    fun twosComplement(number: String, bits: Int): String {
        val decimal = toDecimal(number, 2).toLong()
        val maxValue = (1L shl (bits - 1)) - 1
        val minValue = -(1L shl (bits - 1))
        
        if (decimal > maxValue || decimal < minValue) {
            throw IllegalArgumentException("Number out of range for $bits bits")
        }
        
        val unsigned = if (decimal >= 0) {
            decimal
        } else {
            (1L shl bits) + decimal
        }
        
        var result = fromDecimal(unsigned.toDouble(), 2)
        // 补零到指定位数
        while (result.length < bits) {
            result = "0$result"
        }
        return result
    }
    
    /**
     * 常用进制快速转换（2, 8, 10, 16）
     */
    fun quickConvert(number: String, fromBase: Int): Map<Int, String> {
        val decimal = toDecimal(number, fromBase)
        return mapOf(
            2 to fromDecimal(decimal, 2),
            8 to fromDecimal(decimal, 8),
            10 to fromDecimal(decimal, 10),
            16 to fromDecimal(decimal, 16)
        )
    }
    
    /**
     * 位运算：与
     */
    fun bitAnd(a: String, b: String, base: Int): String {
        val decA = toDecimal(a, base).toLong()
        val decB = toDecimal(b, base).toLong()
        return fromDecimal((decA and decB).toDouble(), base)
    }
    
    /**
     * 位运算：或
     */
    fun bitOr(a: String, b: String, base: Int): String {
        val decA = toDecimal(a, base).toLong()
        val decB = toDecimal(b, base).toLong()
        return fromDecimal((decA or decB).toDouble(), base)
    }
    
    /**
     * 位运算：异或
     */
    fun bitXor(a: String, b: String, base: Int): String {
        val decA = toDecimal(a, base).toLong()
        val decB = toDecimal(b, base).toLong()
        return fromDecimal((decA xor decB).toDouble(), base)
    }
    
    /**
     * 位运算：非
     */
    fun bitNot(a: String, base: Int, bits: Int = 32): String {
        val decA = toDecimal(a, base).toLong()
        val mask = (1L shl bits) - 1
        return fromDecimal((decA.inv() and mask).toDouble(), base)
    }
    
    /**
     * 左移
     */
    fun shiftLeft(a: String, base: Int, positions: Int): String {
        val decA = toDecimal(a, base).toLong()
        return fromDecimal((decA shl positions).toDouble(), base)
    }
    
    /**
     * 右移
     */
    fun shiftRight(a: String, base: Int, positions: Int): String {
        val decA = toDecimal(a, base).toLong()
        return fromDecimal((decA shr positions).toDouble(), base)
    }
}
