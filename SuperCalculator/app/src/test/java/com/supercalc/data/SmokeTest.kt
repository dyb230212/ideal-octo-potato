package com.supercalc.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SmokeTest {

    @Test
    fun expressionBasic() {
        val ev = ExpressionEvaluator()
        assertEquals(3.0, ev.evaluate("1+2"), 1e-9)
        assertEquals(1024.0, ev.evaluate("2^10"), 1e-9)
        assertEquals(1.0, ev.evaluate("10 mod 3"), 1e-9)
        assertEquals(6.0, ev.evaluate("gcd(12,18)"), 1e-9)
        assertEquals(120.0, ev.evaluate("5!"), 1e-9)
    }

    @Test
    fun expressionFunctions() {
        val ev = ExpressionEvaluator()
        ev.angleMode = ExpressionEvaluator.AngleMode.DEGREE
        assertEquals(0.5, ev.evaluate("sin(30)"), 1e-9)
        assertEquals(1.0, ev.evaluate("cos(0)"), 1e-9)
        assertEquals(1.0, ev.evaluate("log(10)"), 1e-9)
        assertEquals(2.0, ev.evaluate("sqrt(4)"), 1e-9)
    }

    @Test
    fun expressionCalculus() {
        val ev = ExpressionEvaluator()
        val integral = ev.evaluate("defint(x^2,0,1)")
        assertTrue("defint got $integral", kotlin.math.abs(integral - 1.0 / 3.0) < 0.01)
    }

    @Test
    fun baseConverter() {
        val bc = BaseConverter()
        assertEquals("FF", bc.convert("255", 10, 16))
        assertEquals("11111111", bc.convert("255", 10, 2))
        assertEquals("255", bc.convert("FF", 16, 10))
        assertEquals("100000", bc.convert("32", 10, 2))
    }

    @Test
    fun unitConverter() {
        val uc = UnitConverter()
        val km = uc.convert("length", 1.0, "kilometer", "meter")
        assertEquals(1000.0, km, 1e-6)
        val sec = uc.convert("time", 1.0, "hour", "second")
        assertEquals(3600.0, sec, 1e-6)
    }

    @Test
    fun equationSolver() {
        val es = EquationSolver()
        val linear = es.solveLinear(2.0, -4.0)
        assertEquals(2.0, linear.solutions[0], 1e-9)
        val quad = es.solveQuadratic(1.0, -3.0, 2.0)
        assertEquals(2, quad.solutions.size)
        assertEquals(2.0, quad.solutions[0], 1e-9)
        assertEquals(1.0, quad.solutions[1], 1e-9)
    }

    @Test
    fun plotterEvaluates() {
        val fp = FunctionPlotter()
        val data = fp.computePoints("x^2", -2.0, 2.0)
        assertTrue(data.points.isNotEmpty())
        assertTrue(data.points.size >= 2)
    }
}
