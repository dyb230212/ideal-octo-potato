package com.supercalc.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.supercalc.data.EquationSolver
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel

/**
 * 解方程屏幕
 * 一元一次 / 一元二次 / 二元一次 / 三元一次 / 数值求解
 */
@Composable
fun EquationSolverScreen() {
    val solver = remember { EquationSolver() }
    val viewModel: CalculatorViewModel = viewModel()
    val language by viewModel.language.collectAsState()
    val s = I18n.stringsFor(language)

    var equationType by remember { mutableStateOf(0) }
    var solution by remember { mutableStateOf<EquationSolver.Solution?>(null) }

    // 一元一次
    var a1 by remember { mutableStateOf("1") }
    var b1 by remember { mutableStateOf("0") }

    // 一元二次
    var qa by remember { mutableStateOf("1") }
    var qb by remember { mutableStateOf("0") }
    var qc by remember { mutableStateOf("0") }

    // 二元一次
    var e1a by remember { mutableStateOf("1") }
    var e1b by remember { mutableStateOf("1") }
    var e1c by remember { mutableStateOf("1") }
    var e2a by remember { mutableStateOf("1") }
    var e2b by remember { mutableStateOf("-1") }
    var e2c by remember { mutableStateOf("0") }

    // 三元一次
    var t1a by remember { mutableStateOf("1") }
    var t1b by remember { mutableStateOf("1") }
    var t1c by remember { mutableStateOf("1") }
    var t1d by remember { mutableStateOf("6") }
    var t2a by remember { mutableStateOf("1") }
    var t2b by remember { mutableStateOf("2") }
    var t2c by remember { mutableStateOf("-1") }
    var t2d by remember { mutableStateOf("2") }
    var t3a by remember { mutableStateOf("2") }
    var t3b by remember { mutableStateOf("-1") }
    var t3c by remember { mutableStateOf("1") }
    var t3d by remember { mutableStateOf("3") }

    // 数值求解
    var nExpr by remember { mutableStateOf("x^3-2x-5") }
    var nX0 by remember { mutableStateOf("1") }

    val equationTypes = listOf(
        s.eqLinearOne, s.eqQuadratic, s.eqLinearTwo, s.eqLinearThree, s.eqNumeric
    )

    fun solve() {
        try {
            solution = when (equationType) {
                0 -> solver.solveLinear(
                    a1.toDoubleOrNull() ?: 0.0,
                    b1.toDoubleOrNull() ?: 0.0
                )
                1 -> solver.solveQuadratic(
                    qa.toDoubleOrNull() ?: 0.0,
                    qb.toDoubleOrNull() ?: 0.0,
                    qc.toDoubleOrNull() ?: 0.0
                )
                2 -> solver.solveLinearSystem2(
                    e1a.toDoubleOrNull() ?: 0.0, e1b.toDoubleOrNull() ?: 0.0, e1c.toDoubleOrNull() ?: 0.0,
                    e2a.toDoubleOrNull() ?: 0.0, e2b.toDoubleOrNull() ?: 0.0, e2c.toDoubleOrNull() ?: 0.0
                )
                3 -> solver.solveLinearSystem3(
                    t1a.toDoubleOrNull() ?: 0.0, t1b.toDoubleOrNull() ?: 0.0, t1c.toDoubleOrNull() ?: 0.0, t1d.toDoubleOrNull() ?: 0.0,
                    t2a.toDoubleOrNull() ?: 0.0, t2b.toDoubleOrNull() ?: 0.0, t2c.toDoubleOrNull() ?: 0.0, t2d.toDoubleOrNull() ?: 0.0,
                    t3a.toDoubleOrNull() ?: 0.0, t3b.toDoubleOrNull() ?: 0.0, t3c.toDoubleOrNull() ?: 0.0, t3d.toDoubleOrNull() ?: 0.0
                )
                4 -> solver.solveNewton(nExpr, nX0.toDoubleOrNull() ?: 1.0)
                else -> null
            }
        } catch (e: Exception) {
            solution = EquationSolver.Solution(
                type = s.error,
                hasSolution = false,
                message = e.message ?: s.computeError
            )
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text(
            text = s.equationTitle,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold
        )

        ScrollableTabRow(
            selectedTabIndex = equationType,
            containerColor = MaterialTheme.colorScheme.background,
            edgePadding = 8.dp
        ) {
            equationTypes.forEachIndexed { index, type ->
                Tab(
                    selected = equationType == index,
                    onClick = {
                        equationType = index
                        solution = null
                    },
                    text = { Text(type, fontSize = 11.sp) }
                )
            }
        }

        // 输入区域
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                when (equationType) {
                    0 -> {
                        Text("${s.eqEquationForm}: ax + b = 0", style = MaterialTheme.typography.bodyMedium)
                        Spacer(modifier = Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(a1, { a1 = it }, "a", Modifier.weight(1f))
                            NumField(b1, { b1 = it }, "b", Modifier.weight(1f))
                        }
                    }
                    1 -> {
                        Text("${s.eqEquationForm}: ax² + bx + c = 0", style = MaterialTheme.typography.bodyMedium)
                        Spacer(modifier = Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(qa, { qa = it }, "a", Modifier.weight(1f))
                            NumField(qb, { qb = it }, "b", Modifier.weight(1f))
                            NumField(qc, { qc = it }, "c", Modifier.weight(1f))
                        }
                    }
                    2 -> {
                        Text(s.eqSystemForm, style = MaterialTheme.typography.bodyMedium)
                        Text("  a₁x + b₁y = c₁", style = MaterialTheme.typography.bodySmall)
                        Text("  a₂x + b₂y = c₂", style = MaterialTheme.typography.bodySmall)
                        Spacer(modifier = Modifier.height(12.dp))
                        Text(s.eqFirstEquation, style = MaterialTheme.typography.labelMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(e1a, { e1a = it }, "a₁", Modifier.weight(1f))
                            NumField(e1b, { e1b = it }, "b₁", Modifier.weight(1f))
                            NumField(e1c, { e1c = it }, "c₁", Modifier.weight(1f))
                        }
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(s.eqSecondEquation, style = MaterialTheme.typography.labelMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(e2a, { e2a = it }, "a₂", Modifier.weight(1f))
                            NumField(e2b, { e2b = it }, "b₂", Modifier.weight(1f))
                            NumField(e2c, { e2c = it }, "c₂", Modifier.weight(1f))
                        }
                    }
                    3 -> {
                        Text(s.eqSystemForm, style = MaterialTheme.typography.bodyMedium)
                        Text("  a₁x + b₁y + c₁z = d₁", style = MaterialTheme.typography.bodySmall)
                        Text("  a₂x + b₂y + c₂z = d₂", style = MaterialTheme.typography.bodySmall)
                        Text("  a₃x + b₃y + c₃z = d₃", style = MaterialTheme.typography.bodySmall)
                        Spacer(modifier = Modifier.height(12.dp))
                        Text(s.eqFirstEquation, style = MaterialTheme.typography.labelMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(t1a, { t1a = it }, "a₁", Modifier.weight(1f))
                            NumField(t1b, { t1b = it }, "b₁", Modifier.weight(1f))
                            NumField(t1c, { t1c = it }, "c₁", Modifier.weight(1f))
                            NumField(t1d, { t1d = it }, "d₁", Modifier.weight(1f))
                        }
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(s.eqSecondEquation, style = MaterialTheme.typography.labelMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(t2a, { t2a = it }, "a₂", Modifier.weight(1f))
                            NumField(t2b, { t2b = it }, "b₂", Modifier.weight(1f))
                            NumField(t2c, { t2c = it }, "c₂", Modifier.weight(1f))
                            NumField(t2d, { t2d = it }, "d₂", Modifier.weight(1f))
                        }
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(s.eqThirdEquation, style = MaterialTheme.typography.labelMedium)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            NumField(t3a, { t3a = it }, "a₃", Modifier.weight(1f))
                            NumField(t3b, { t3b = it }, "b₃", Modifier.weight(1f))
                            NumField(t3c, { t3c = it }, "c₃", Modifier.weight(1f))
                            NumField(t3d, { t3d = it }, "d₃", Modifier.weight(1f))
                        }
                    }
                    4 -> {
                        Text("${s.eqEquationForm}: f(x) = 0（牛顿迭代）", style = MaterialTheme.typography.bodyMedium)
                        Spacer(modifier = Modifier.height(12.dp))
                        OutlinedTextField(
                            value = nExpr,
                            onValueChange = { nExpr = it },
                            label = { Text(s.eqExpression) },
                            modifier = Modifier.fillMaxWidth(),
                            singleLine = true
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        NumField(nX0, { nX0 = it }, s.eqInitialGuess, Modifier.weight(1f))
                    }
                }

                Spacer(modifier = Modifier.height(16.dp))

                Button(
                    onClick = { solve() },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(s.eqSolve)
                }
            }
        }

        // 结果区域
        solution?.let { sol ->
            Card(
                colors = CardDefaults.cardColors(
                    containerColor = if (sol.hasSolution)
                        MaterialTheme.colorScheme.primaryContainer
                    else
                        MaterialTheme.colorScheme.errorContainer
                )
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = sol.type,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold
                    )

                    Spacer(modifier = Modifier.height(8.dp))

                    if (sol.hasSolution && sol.solutions.isNotEmpty()) {
                        Text(s.eqSolution, style = MaterialTheme.typography.bodyMedium)
                        if (sol.solutions.size == 1) {
                            Text(
                                "x = ${formatNumber(sol.solutions[0])}",
                                style = MaterialTheme.typography.headlineSmall,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.primary
                            )
                        } else {
                            sol.solutions.forEachIndexed { index, value ->
                                Text(
                                    "x${index + 1} = ${formatNumber(value)}",
                                    style = MaterialTheme.typography.titleLarge,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.primary
                                )
                            }
                        }
                    } else if (sol.hasSolution && sol.solutionPairs.isNotEmpty()) {
                        Text(s.eqSolution, style = MaterialTheme.typography.bodyMedium)
                        sol.solutionPairs.forEach { (x, y) ->
                            Text(
                                "x = ${formatNumber(x)}",
                                style = MaterialTheme.typography.titleLarge,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.primary
                            )
                            Text(
                                "y = ${formatNumber(y)}",
                                style = MaterialTheme.typography.titleLarge,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.primary
                            )
                        }
                    } else {
                        Text(
                            text = sol.message.ifEmpty { s.eqNoSolution },
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.error
                        )
                    }

                    if (sol.steps.isNotEmpty()) {
                        Spacer(modifier = Modifier.height(12.dp))
                        Text(s.eqSteps, style = MaterialTheme.typography.labelMedium)
                        Spacer(modifier = Modifier.height(4.dp))
                        sol.steps.forEach { step ->
                            Text(
                                step,
                                style = MaterialTheme.typography.bodySmall,
                                modifier = Modifier.padding(start = 8.dp, top = 2.dp)
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun NumField(
    value: String,
    onChange: (String) -> Unit,
    label: String,
    modifier: Modifier = Modifier
) {
    OutlinedTextField(
        value = value,
        onValueChange = onChange,
        label = { Text(label) },
        modifier = modifier,
        singleLine = true
    )
}

private fun formatNumber(value: Double): String {
    if (value.isNaN()) return "NaN"
    if (value == value.toLong().toDouble()) {
        return value.toLong().toString()
    }
    return String.format("%.6f", value).trimEnd('0').trimEnd('.')
}
