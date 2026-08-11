package com.supercalc.data

import kotlin.math.sqrt
import kotlin.math.abs

/**
 * 方程求解器
 * 支持一元一次、一元二次、二元一次方程组等
 */
class EquationSolver {
    
    data class Solution(
        val type: String,
        val solutions: List<Double> = emptyList(),
        val solutionPairs: List<Pair<Double, Double>> = emptyList(),
        val steps: List<String> = emptyList(),
        val hasSolution: Boolean = true,
        val message: String = ""
    )
    
    /**
     * 解一元一次方程: ax + b = 0
     */
    fun solveLinear(a: Double, b: Double): Solution {
        val steps = mutableListOf<String>()
        steps.add("方程形式: ${a}x + $b = 0")
        
        if (abs(a) < 1e-10) {
            return if (abs(b) < 1e-10) {
                Solution(
                    type = "一元一次方程",
                    hasSolution = true,
                    steps = steps + listOf("a = 0 且 b = 0", "方程有无穷多解"),
                    message = "无穷多解"
                )
            } else {
                Solution(
                    type = "一元一次方程",
                    hasSolution = false,
                    steps = steps + listOf("a = 0 但 b ≠ 0", "方程无解"),
                    message = "无解"
                )
            }
        }
        
        steps.add("移项: ${a}x = ${-b}")
        steps.add("x = ${-b} / $a")
        val x = -b / a
        steps.add("x = $x")
        
        return Solution(
            type = "一元一次方程",
            solutions = listOf(x),
            steps = steps
        )
    }
    
    /**
     * 解一元二次方程: ax² + bx + c = 0
     */
    fun solveQuadratic(a: Double, b: Double, c: Double): Solution {
        val steps = mutableListOf<String>()
        steps.add("方程形式: ${a}x² + ${b}x + $c = 0")
        
        if (abs(a) < 1e-10) {
            // 退化为一元一次方程
            steps.add("a = 0，退化为一元一次方程")
            return solveLinear(b, c)
        }
        
        // 计算判别式
        steps.add("计算判别式 Δ = b² - 4ac")
        val delta = b * b - 4 * a * c
        steps.add("Δ = ${b}² - 4 × $a × $c = $delta")
        
        return when {
            delta > 1e-10 -> {
                steps.add("Δ > 0，有两个不同的实根")
                steps.add("x = (-b ± √Δ) / (2a)")
                val sqrtDelta = sqrt(delta)
                val x1 = (-b + sqrtDelta) / (2 * a)
                val x2 = (-b - sqrtDelta) / (2 * a)
                steps.add("x₁ = (-$b + $sqrtDelta) / ${2*a} = $x1")
                steps.add("x₂ = (-$b - $sqrtDelta) / ${2*a} = $x2")
                Solution(
                    type = "一元二次方程",
                    solutions = listOf(x1, x2),
                    steps = steps
                )
            }
            abs(delta) <= 1e-10 -> {
                steps.add("Δ = 0，有一个重根")
                steps.add("x = -b / (2a)")
                val x = -b / (2 * a)
                steps.add("x = ${-b} / ${2*a} = $x")
                Solution(
                    type = "一元二次方程",
                    solutions = listOf(x),
                    steps = steps
                )
            }
            else -> {
                steps.add("Δ < 0，无实根（有两个共轭复根）")
                val realPart = -b / (2 * a)
                val imagPart = sqrt(-delta) / (2 * a)
                steps.add("x₁ = $realPart + ${imagPart}i")
                steps.add("x₂ = $realPart - ${imagPart}i")
                Solution(
                    type = "一元二次方程",
                    hasSolution = false,
                    steps = steps,
                    message = "无实根（复根: $realPart ± ${imagPart}i）"
                )
            }
        }
    }
    
    /**
     * 解二元一次方程组:
     * a1*x + b1*y = c1
     * a2*x + b2*y = c2
     * 
     * 使用克莱姆法则
     */
    fun solveLinearSystem2(a1: Double, b1: Double, c1: Double,
                           a2: Double, b2: Double, c2: Double): Solution {
        val steps = mutableListOf<String>()
        steps.add("方程组:")
        steps.add("  ${a1}x + ${b1}y = $c1")
        steps.add("  ${a2}x + ${b2}y = $c2")
        steps.add("使用克莱姆法则求解")
        
        // 系数行列式
        val D = a1 * b2 - a2 * b1
        steps.add("系数行列式 D = a1*b2 - a2*b1 = $a1*$b2 - $a2*$b1 = $D")
        
        if (abs(D) < 1e-10) {
            // 检查是否无解或无穷多解
            val Dx = c1 * b2 - c2 * b1
            val Dy = a1 * c2 - a2 * c1
            
            return if (abs(Dx) < 1e-10 && abs(Dy) < 1e-10) {
                steps.add("D = 0 且 Dx = Dy = 0")
                steps.add("方程组有无穷多解")
                Solution(
                    type = "二元一次方程组",
                    hasSolution = true,
                    steps = steps,
                    message = "无穷多解（两方程重合）"
                )
            } else {
                steps.add("D = 0 但 Dx 或 Dy ≠ 0")
                steps.add("方程组无解")
                Solution(
                    type = "二元一次方程组",
                    hasSolution = false,
                    steps = steps,
                    message = "无解（两方程平行）"
                )
            }
        }
        
        val Dx = c1 * b2 - c2 * b1
        val Dy = a1 * c2 - a2 * c1
        
        steps.add("Dx = c1*b2 - c2*b1 = $c1*$b2 - $c2*$b1 = $Dx")
        steps.add("Dy = a1*c2 - a2*c1 = $a1*$c2 - $a2*$c1 = $Dy")
        
        val x = Dx / D
        val y = Dy / D
        
        steps.add("x = Dx / D = $Dx / $D = $x")
        steps.add("y = Dy / D = $Dy / $D = $y")
        
        return Solution(
            type = "二元一次方程组",
            solutionPairs = listOf(x to y),
            steps = steps
        )
    }
    
    /**
     * 解三元一次方程组:
     * a1*x + b1*y + c1*z = d1
     * a2*x + b2*y + c2*z = d2
     * a3*x + b3*y + c3*z = d3
     * 
     * 使用高斯消元法
     */
    fun solveLinearSystem3(
        a1: Double, b1: Double, c1: Double, d1: Double,
        a2: Double, b2: Double, c2: Double, d2: Double,
        a3: Double, b3: Double, c3: Double, d3: Double
    ): Solution {
        val steps = mutableListOf<String>()
        steps.add("三元一次方程组:")
        steps.add("  ${a1}x + ${b1}y + ${c1}z = $d1")
        steps.add("  ${a2}x + ${b2}y + ${c2}z = $d2")
        steps.add("  ${a3}x + ${b3}y + ${c3}z = $d3")
        steps.add("使用高斯消元法求解")
        
        // 增广矩阵
        val matrix = arrayOf(
            doubleArrayOf(a1, b1, c1, d1),
            doubleArrayOf(a2, b2, c2, d2),
            doubleArrayOf(a3, b3, c3, d3)
        )
        
        // 前向消元
        for (i in 0..2) {
            // 找主元
            var maxRow = i
            for (k in i+1..2) {
                if (abs(matrix[k][i]) > abs(matrix[maxRow][i])) {
                    maxRow = k
                }
            }
            
            // 交换行
            val temp = matrix[i]
            matrix[i] = matrix[maxRow]
            matrix[maxRow] = temp
            
            if (abs(matrix[i][i]) < 1e-10) {
                continue
            }
            
            // 消元
            for (k in i+1..2) {
                val factor = matrix[k][i] / matrix[i][i]
                for (j in i..3) {
                    matrix[k][j] -= factor * matrix[i][j]
                }
            }
        }
        
        steps.add("消元后的上三角矩阵:")
        for (i in 0..2) {
            steps.add("  [${matrix[i][0]}, ${matrix[i][1]}, ${matrix[i][2]} | ${matrix[i][3]}]")
        }
        
        // 回代求解
        val x = DoubleArray(3)
        for (i in 2 downTo 0) {
            if (abs(matrix[i][i]) < 1e-10) {
                if (abs(matrix[i][3]) > 1e-10) {
                    return Solution(
                        type = "三元一次方程组",
                        hasSolution = false,
                        steps = steps,
                        message = "无解"
                    )
                }
                continue
            }
            
            var sum = matrix[i][3]
            for (j in i+1..2) {
                sum -= matrix[i][j] * x[j]
            }
            x[i] = sum / matrix[i][i]
        }
        
        steps.add("回代求解:")
        steps.add("  z = ${x[2]}")
        steps.add("  y = ${x[1]}")
        steps.add("  x = ${x[0]}")
        
        return Solution(
            type = "三元一次方程组",
            solutions = x.toList(),
            steps = steps
        )
    }
    
    /**
     * 数值求解方程（牛顿迭代法）
     * 用于高次方程、超越方程等
     */
    fun solveNewton(expression: String, x0: Double = 1.0, maxIter: Int = 100, tol: Double = 1e-10): Solution {
        val steps = mutableListOf<String>()
        steps.add("使用牛顿迭代法求解方程 f(x) = 0")
        steps.add("初始值 x₀ = $x0")
        steps.add("精度: $tol, 最大迭代次数: $maxIter")
        
        val evaluator = ExpressionEvaluator()
        
        var x = x0
        val h = 1e-7
        
        for (i in 1..maxIter) {
            // f(x)
            val fx = try {
                evaluator.evaluate(expression.replace("x", "($x)"))
            } catch (e: Exception) {
                return Solution(
                    type = "数值求解",
                    hasSolution = false,
                    steps = steps,
                    message = "表达式计算错误: ${e.message}"
                )
            }
            
            // f'(x) 数值微分
            val fxh = try {
                evaluator.evaluate(expression.replace("x", "(${x + h})"))
            } catch (e: Exception) {
                return Solution(
                    type = "数值求解",
                    hasSolution = false,
                    steps = steps,
                    message = "表达式计算错误: ${e.message}"
                )
            }
            
            val fpx = (fxh - fx) / h
            
            if (abs(fpx) < 1e-15) {
                steps.add("第 $i 次迭代: 导数接近零，迭代失败")
                return Solution(
                    type = "数值求解",
                    hasSolution = false,
                    steps = steps,
                    message = "导数为零，无法继续迭代"
                )
            }
            
            val xNew = x - fx / fpx
            steps.add("第 $i 次迭代: x = $xNew, f(x) = $fx")
            
            if (abs(xNew - x) < tol) {
                steps.add("收敛! 解: x = $xNew")
                return Solution(
                    type = "数值求解（牛顿法）",
                    solutions = listOf(xNew),
                    steps = steps
                )
            }
            
            x = xNew
        }
        
        steps.add("达到最大迭代次数，未完全收敛")
        return Solution(
            type = "数值求解（牛顿法）",
            solutions = listOf(x),
            steps = steps,
            message = "近似解（未完全收敛）"
        )
    }
    
    /**
     * 简单根式方程求解（数值方法）
     */
    fun solveRadical(a: Double, b: Double, c: Double): Solution {
        // √(ax + b) = c
        val steps = mutableListOf<String>()
        steps.add("方程形式: √(${a}x + $b) = $c")
        
        if (c < 0) {
            steps.add("右边为负数，无实根")
            return Solution(
                type = "根式方程",
                hasSolution = false,
                steps = steps,
                message = "无实根（算术平方根非负）"
            )
        }
        
        steps.add("两边平方: ${a}x + $b = ${c*c}")
        steps.add("${a}x = ${c*c - b}")
        
        if (abs(a) < 1e-10) {
            return if (abs(c*c - b) < 1e-10) {
                Solution(
                    type = "根式方程",
                    hasSolution = true,
                    steps = steps + listOf("a = 0 且等式成立", "无穷多解"),
                    message = "无穷多解"
                )
            } else {
                Solution(
                    type = "根式方程",
                    hasSolution = false,
                    steps = steps + listOf("a = 0 且等式不成立", "无解"),
                    message = "无解"
                )
            }
        }
        
        val x = (c*c - b) / a
        steps.add("x = ${c*c - b} / $a = $x")
        
        // 验根
        val check = a * x + b
        if (check < -1e-10) {
            steps.add("验根: ${a}*$x + $b = $check < 0，增根")
            return Solution(
                type = "根式方程",
                hasSolution = false,
                steps = steps,
                message = "无解（增根）"
            )
        }
        
        steps.add("验根: 解有效")
        return Solution(
            type = "根式方程",
            solutions = listOf(x),
            steps = steps
        )
    }
}
