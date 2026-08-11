package com.supercalc.ui.screens

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.supercalc.data.FunctionPlotter
import com.supercalc.data.FunctionPlotter.PlotPoint
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel
import androidx.lifecycle.viewmodel.compose.viewModel

private val functionColors = listOf(
    Color(0xFF4A90D9), Color(0xFF10B981), Color(0xFFF59E0B),
    Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFFEC4899)
)

/**
 * 函数绘图屏幕
 * 支持多函数同屏、缩放、交点标注
 */
@Composable
fun FunctionPlotScreen() {
    val plotter = remember { FunctionPlotter() }
    val viewModel: CalculatorViewModel = viewModel()
    val language by viewModel.language.collectAsState()
    val s = I18n.stringsFor(language)

    var expressions by remember { mutableStateOf(listOf("sin(x)")) }
    var newExpression by remember { mutableStateOf("") }
    var plotDataList by remember { mutableStateOf<List<FunctionPlotter.PlotData>>(emptyList()) }
    var xMin by remember { mutableStateOf(-10.0) }
    var xMax by remember { mutableStateOf(10.0) }
    var intersections by remember { mutableStateOf<List<PlotPoint>>(emptyList()) }
    var errorMessage by remember { mutableStateOf("") }

    fun plot() {
        try {
            val valid = expressions.filter { it.isNotBlank() }
            if (valid.isEmpty()) {
                plotDataList = emptyList()
                errorMessage = ""
                return
            }
            plotDataList = valid.map { plotter.computePoints(it, xMin, xMax) }
            // 交点：两两函数求交点
            val allIntersections = mutableListOf<PlotPoint>()
            for (i in valid.indices) {
                for (j in i + 1 until valid.size) {
                    allIntersections += plotter.findIntersections(valid[i], valid[j], xMin, xMax)
                }
            }
            intersections = allIntersections
            errorMessage = ""
        } catch (e: Exception) {
            errorMessage = e.message ?: s.plotError
            plotDataList = emptyList()
        }
    }

    LaunchedEffect(Unit) {
        plot()
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(12.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            text = s.plotTitle,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold
        )

        // 函数列表
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Column(modifier = Modifier.padding(12.dp)) {
                expressions.forEachIndexed { index, expr ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(10.dp)
                                .background(
                                    functionColors[index % functionColors.size],
                                    RoundedCornerShape(5.dp)
                                )
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = expr,
                            modifier = Modifier.weight(1f),
                            style = MaterialTheme.typography.bodyMedium
                        )
                        IconButton(
                            onClick = {
                                if (expressions.size > 1) {
                                    expressions = expressions.filterIndexed { i, _ -> i != index }
                                    plot()
                                }
                            },
                            enabled = expressions.size > 1
                        ) {
                            Icon(
                                Icons.Default.Close,
                                contentDescription = s.plotRemove,
                                modifier = Modifier.size(16.dp)
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))

                // 添加函数
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedTextField(
                        value = newExpression,
                        onValueChange = { newExpression = it },
                        label = { Text(s.plotEnterFunction) },
                        modifier = Modifier.weight(1f),
                        singleLine = true
                    )
                    FilledTonalIconButton(
                        onClick = {
                            if (newExpression.isNotBlank()) {
                                expressions = expressions + newExpression
                                newExpression = ""
                                plot()
                            }
                        }
                    ) {
                        Icon(Icons.Default.Add, contentDescription = s.plotAddFunction)
                    }
                }

                if (errorMessage.isNotEmpty()) {
                    Spacer(modifier = Modifier.height(4.dp))
                    Text(
                        errorMessage,
                        color = MaterialTheme.colorScheme.error,
                        style = MaterialTheme.typography.bodySmall
                    )
                }

                Spacer(modifier = Modifier.height(8.dp))

                // 范围与操作
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = if (xMin == xMin.toLong().toDouble()) xMin.toLong().toString() else xMin.toString(),
                        onValueChange = { xMin = it.toDoubleOrNull() ?: xMin },
                        label = { Text(s.plotXmin) },
                        modifier = Modifier.weight(1f),
                        singleLine = true
                    )
                    OutlinedTextField(
                        value = if (xMax == xMax.toLong().toDouble()) xMax.toLong().toString() else xMax.toString(),
                        onValueChange = { xMax = it.toDoubleOrNull() ?: xMax },
                        label = { Text(s.plotXmax) },
                        modifier = Modifier.weight(1f),
                        singleLine = true
                    )
                }

                Spacer(modifier = Modifier.height(8.dp))

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = { plot() }, modifier = Modifier.weight(1f)) {
                        Text(s.plotDraw)
                    }
                    OutlinedButton(
                        onClick = {
                            xMin = -10.0
                            xMax = 10.0
                            plot()
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Text(s.plotReset)
                    }
                    OutlinedButton(
                        onClick = {
                            expressions = listOf("sin(x)")
                            newExpression = ""
                            xMin = -10.0
                            xMax = 10.0
                            plotDataList = emptyList()
                            intersections = emptyList()
                            plot()
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Text(s.plotClear)
                    }
                }
            }
        }

        // 绘图画布
        Card(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Box(modifier = Modifier.fillMaxSize()) {
                if (plotDataList.isNotEmpty()) {
                    MultiFunctionCanvas(
                        plotDataList = plotDataList,
                        intersections = intersections,
                        xMin = xMin,
                        xMax = xMax
                    )
                } else {
                    Box(
                        modifier = Modifier.fillMaxSize(),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            s.plotNoData,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }

        // 快捷函数与缩放
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            QuickFunctionButton(s.plotZoomIn) {
                val range = xMax - xMin
                val center = (xMin + xMax) / 2
                xMin = center - range / 4
                xMax = center + range / 4
                plot()
            }
            QuickFunctionButton(s.plotZoomOut) {
                val range = xMax - xMin
                val center = (xMin + xMax) / 2
                xMin = center - range
                xMax = center + range
                plot()
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            QuickFunctionButton("sin(x)") { expressions = listOf("sin(x)"); plot() }
            QuickFunctionButton("cos(x)") { expressions = listOf("cos(x)"); plot() }
            QuickFunctionButton("x^2") { expressions = listOf("x^2"); plot() }
            QuickFunctionButton("exp(x)") { expressions = listOf("exp(x)"); plot() }
        }
    }
}

@Composable
private fun MultiFunctionCanvas(
    plotDataList: List<FunctionPlotter.PlotData>,
    intersections: List<PlotPoint>,
    xMin: Double,
    xMax: Double
) {
    val gridColor = MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)
    val axisColor = MaterialTheme.colorScheme.onSurfaceVariant

    // 汇总所有曲线范围
    val allY = plotDataList.filter { it.hasData && it.points.isNotEmpty() }
    val yMin = allY.minOfOrNull { it.yMin } ?: -10.0
    val yMax = allY.maxOfOrNull { it.yMax } ?: 10.0

    Canvas(
        modifier = Modifier
            .fillMaxSize()
            .padding(12.dp)
    ) {
        val width = size.width
        val height = size.height

        val xRange = xMax - xMin
        val yRange = (yMax - yMin).coerceAtLeast(1e-6)

        fun mapX(x: Double): Float {
            return ((x - xMin) / xRange * width).toFloat()
        }

        fun mapY(y: Double): Float {
            return (height - (y - yMin) / yRange * height).toFloat()
        }

        // 网格线
        for (i in 0..10) {
            val x = xMin + xRange * i / 10
            drawLine(
                color = gridColor,
                start = Offset(mapX(x), 0f),
                end = Offset(mapX(x), height),
                strokeWidth = 1f
            )
        }
        for (i in 0..8) {
            val y = yMin + yRange * i / 8
            drawLine(
                color = gridColor,
                start = Offset(0f, mapY(y)),
                end = Offset(width, mapY(y)),
                strokeWidth = 1f
            )
        }

        // 坐标轴
        if (yMin <= 0 && yMax >= 0) {
            drawLine(
                color = axisColor,
                start = Offset(0f, mapY(0.0)),
                end = Offset(width, mapY(0.0)),
                strokeWidth = 2f
            )
        }
        if (xMin <= 0 && xMax >= 0) {
            drawLine(
                color = axisColor,
                start = Offset(mapX(0.0), 0f),
                end = Offset(mapX(0.0), height),
                strokeWidth = 2f
            )
        }

        // 绘制多条曲线
        plotDataList.forEachIndexed { index, data ->
            val color = functionColors[index % functionColors.size]
            if (data.hasData && data.points.size >= 2) {
                val path = Path()
                var started = false
                var prevY = 0.0

                for (point in data.points) {
                    val px = mapX(point.x)
                    val py = mapY(point.y)

                    if (started && kotlin.math.abs(point.y - prevY) > yRange * 0.5) {
                        started = false
                    }

                    if (!started) {
                        path.moveTo(px, py)
                        started = true
                    } else {
                        path.lineTo(px, py)
                    }

                    prevY = point.y
                }

                drawPath(
                    path = path,
                    color = color,
                    style = Stroke(width = 3f)
                )
            }
        }

        // 交点标注
        for (point in intersections) {
            val px = mapX(point.x)
            val py = mapY(point.y)
            drawCircle(
                color = Color(0xFFEF4444),
                radius = 6f,
                center = Offset(px, py)
            )
            drawCircle(
                color = Color.White,
                radius = 2.5f,
                center = Offset(px, py)
            )
        }
    }
}

@Composable
private fun RowScope.QuickFunctionButton(text: String, onClick: () -> Unit) {
    OutlinedButton(
        onClick = onClick,
        modifier = Modifier.weight(1f),
        contentPadding = PaddingValues(horizontal = 4.dp, vertical = 6.dp)
    ) {
        Text(text, fontSize = 11.sp)
    }
}
