package com.supercalc.data

import kotlin.math.*

/**
 * 函数绘图数据生成器
 * 计算函数在指定区间内的点坐标
 */
class FunctionPlotter {
    
    data class PlotPoint(val x: Double, val y: Double)
    
    data class PlotData(
        val points: List<PlotPoint>,
        val xMin: Double,
        val xMax: Double,
        val yMin: Double,
        val yMax: Double,
        val hasData: Boolean = true
    )
    
    private val evaluator = ExpressionEvaluator()
    
    /**
     * 计算函数在指定区间内的点
     */
    fun computePoints(
        expression: String,
        xMin: Double = -10.0,
        xMax: Double = 10.0,
        numPoints: Int = 500
    ): PlotData {
        if (expression.isBlank()) {
            return PlotData(emptyList(), xMin, xMax, -10.0, 10.0, false)
        }
        
        val points = mutableListOf<PlotPoint>()
        var yMin = Double.MAX_VALUE
        var yMax = -Double.MAX_VALUE
        
        val step = (xMax - xMin) / numPoints
        var x = xMin
        
        for (i in 0..numPoints) {
            try {
                val y = evaluateFunction(expression, x)
                if (y.isFinite() && !y.isNaN()) {
                    points.add(PlotPoint(x, y))
                    if (y < yMin) yMin = y
                    if (y > yMax) yMax = y
                }
            } catch (e: Exception) {
                // 跳过无效点（如奇点）
            }
            x += step
        }
        
        // 如果没有有效点，返回默认范围
        if (points.isEmpty()) {
            return PlotData(emptyList(), xMin, xMax, -10.0, 10.0, false)
        }
        
        // 给y范围留一点边距
        val yRange = yMax - yMin
        val margin = if (yRange > 0) yRange * 0.1 else 1.0
        
        return PlotData(
            points = points,
            xMin = xMin,
            xMax = xMax,
            yMin = yMin - margin,
            yMax = yMax + margin
        )
    }
    
    /**
     * 计算单个点的函数值
     */
    private fun evaluateFunction(expression: String, x: Double): Double {
        // 交给求值器，内部完成符号替换与独立变量 x 的替换
        return evaluator.evaluateAt(expression, "x", x)
    }
    
    /**
     * 求函数零点（数值方法，二分法）
     */
    fun findZeros(
        expression: String,
        xMin: Double = -10.0,
        xMax: Double = 10.0,
        numSamples: Int = 1000
    ): List<Double> {
        val zeros = mutableListOf<Double>()
        val step = (xMax - xMin) / numSamples
        
        var prevY = try {
            evaluateFunction(expression, xMin)
        } catch (e: Exception) {
            Double.NaN
        }
        
        for (i in 1..numSamples) {
            val x = xMin + i * step
            val y = try {
                evaluateFunction(expression, x)
            } catch (e: Exception) {
                Double.NaN
                continue
            }
            
            if (!prevY.isNaN() && !y.isNaN()) {
                // 符号变化表示有零点
                if (prevY * y < 0) {
                    // 二分法精确求解
                    val zero = bisectionMethod(expression, x - step, x)
                    if (!zero.isNaN()) {
                        zeros.add(zero)
                    }
                }
            }
            
            prevY = y
        }
        
        return zeros
    }
    
    /**
     * 二分法求零点
     */
    private fun bisectionMethod(expression: String, a: Double, b: Double, maxIter: Int = 50): Double {
        var left = a
        var right = b
        
        val fLeft = try {
            evaluateFunction(expression, left)
        } catch (e: Exception) {
            return Double.NaN
        }
        
        if (abs(fLeft) < 1e-10) return left
        
        for (i in 0 until maxIter) {
            val mid = (left + right) / 2
            val fMid = try {
                evaluateFunction(expression, mid)
            } catch (e: Exception) {
                return Double.NaN
            }
            
            if (abs(fMid) < 1e-10 || (right - left) < 1e-10) {
                return mid
            }
            
            val fLeftVal = try {
                evaluateFunction(expression, left)
            } catch (e: Exception) {
                return Double.NaN
            }
            
            if (fLeftVal * fMid < 0) {
                right = mid
            } else {
                left = mid
            }
        }
        
        return (left + right) / 2
    }
    
    /**
     * 计算两函数交点
     */
    fun findIntersections(
        expr1: String,
        expr2: String,
        xMin: Double = -10.0,
        xMax: Double = 10.0
    ): List<PlotPoint> {
        // 求 f(x) - g(x) = 0 的零点
        val diffExpr = "($expr1)-($expr2)"
        val zeros = findZeros(diffExpr, xMin, xMax)
        
        return zeros.map { x ->
            val y = try {
                evaluateFunction(expr1, x)
            } catch (e: Exception) {
                0.0
            }
            PlotPoint(x, y)
        }
    }
    
    /**
     * 缩放视图
     */
    fun zoom(
        currentXMin: Double,
        currentXMax: Double,
        currentYMin: Double,
        currentYMax: Double,
        factor: Double,
        centerX: Double = (currentXMin + currentXMax) / 2,
        centerY: Double = (currentYMin + currentYMax) / 2
    ): Quadruple<Double, Double, Double, Double> {
        val xRange = currentXMax - currentXMin
        val yRange = currentYMax - currentYMin
        
        val newXRange = xRange / factor
        val newYRange = yRange / factor
        
        val newXMin = centerX - newXRange / 2
        val newXMax = centerX + newXRange / 2
        val newYMin = centerY - newYRange / 2
        val newYMax = centerY + newYRange / 2
        
        return Quadruple(newXMin, newXMax, newYMin, newYMax)
    }
    
    /**
     * 平移视图
     */
    fun pan(
        currentXMin: Double,
        currentXMax: Double,
        currentYMin: Double,
        currentYMax: Double,
        dx: Double,
        dy: Double
    ): Quadruple<Double, Double, Double, Double> {
        return Quadruple(
            currentXMin + dx,
            currentXMax + dx,
            currentYMin + dy,
            currentYMax + dy
        )
    }
}

// 简单四元组
data class Quadruple<A, B, C, D>(val first: A, val second: B, val third: C, val fourth: D)
