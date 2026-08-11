package com.supercalc.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.supercalc.ui.theme.*
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel

/**
 * 普通计算器屏幕
 */
@Composable
fun BasicCalculatorScreen(
    viewModel: CalculatorViewModel = viewModel()
) {
    val expression by viewModel.expression.collectAsState()
    val result by viewModel.result.collectAsState()
    val showError by viewModel.showError.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    val isDarkMode by viewModel.isDarkMode.collectAsState()
    val angleMode by viewModel.angleMode.collectAsState()
    val history by viewModel.history.collectAsState()
    val language by viewModel.language.collectAsState()

    val s = I18n.stringsFor(language)

    var showHistory by remember { mutableStateOf(false) }

    val colors = if (isDarkMode) {
        CalculatorColors(
            numberBg = BtnNumberDark,
            numberText = BtnNumberTextDark,
            operatorBg = BtnOperatorDark,
            operatorText = BtnOperatorTextDark,
            functionBg = BtnFunctionDark,
            functionText = BtnFunctionTextDark,
            equalsBg = BtnEqualsDark,
            equalsText = BtnEqualsTextDark
        )
    } else {
        CalculatorColors(
            numberBg = BtnNumberLight,
            numberText = BtnNumberTextLight,
            operatorBg = BtnOperatorLight,
            operatorText = BtnOperatorTextLight,
            functionBg = BtnFunctionLight,
            functionText = BtnFunctionTextLight,
            equalsBg = BtnEqualsLight,
            equalsText = BtnEqualsTextLight
        )
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(12.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        // 显示区域
        Card(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            ),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(16.dp),
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.Bottom
            ) {
                Text(
                    text = expression.ifEmpty { "0" },
                    style = MaterialTheme.typography.headlineMedium,
                    color = if (showError) MaterialTheme.colorScheme.error
                    else MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.End,
                    modifier = Modifier.fillMaxWidth()
                )

                Spacer(modifier = Modifier.height(8.dp))

                Text(
                    text = if (showError) errorMessage else result.ifEmpty { "0" },
                    style = MaterialTheme.typography.displaySmall,
                    fontWeight = FontWeight.Bold,
                    color = if (showError) MaterialTheme.colorScheme.error
                    else MaterialTheme.colorScheme.onSurface,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.End,
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }

        // 模式切换栏
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            TextButton(onClick = { viewModel.toggleAngleMode() }) {
                Text(
                    text = if (angleMode.name == "RADIAN") s.rad else s.deg,
                    color = MaterialTheme.colorScheme.primary,
                    fontWeight = FontWeight.Medium
                )
            }

            TextButton(onClick = { showHistory = true }) {
                Text(
                    text = s.history,
                    color = MaterialTheme.colorScheme.primary
                )
            }
        }

        // 按钮区域
        Column(
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CalcButton("AC", { viewModel.clear() }, Modifier.weight(1f), colors.functionBg, colors.functionText)
                CalcButton("⌫", { viewModel.backspace() }, Modifier.weight(1f), colors.functionBg, colors.functionText)
                CalcButton("%", { viewModel.input("%") }, Modifier.weight(1f), colors.functionBg, colors.functionText)
                CalcButton("÷", { viewModel.input("÷") }, Modifier.weight(1f), colors.operatorBg, colors.operatorText)
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CalcButton("7", { viewModel.input("7") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("8", { viewModel.input("8") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("9", { viewModel.input("9") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("×", { viewModel.input("×") }, Modifier.weight(1f), colors.operatorBg, colors.operatorText)
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CalcButton("4", { viewModel.input("4") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("5", { viewModel.input("5") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("6", { viewModel.input("6") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("-", { viewModel.input("-") }, Modifier.weight(1f), colors.operatorBg, colors.operatorText)
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CalcButton("1", { viewModel.input("1") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("2", { viewModel.input("2") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("3", { viewModel.input("3") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("+", { viewModel.input("+") }, Modifier.weight(1f), colors.operatorBg, colors.operatorText)
            }

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                CalcButton("±", { viewModel.negate() }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("0", { viewModel.input("0") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton(".", { viewModel.input(".") }, Modifier.weight(1f), colors.numberBg, colors.numberText)
                CalcButton("=", { viewModel.calculate() }, Modifier.weight(1f), colors.equalsBg, colors.equalsText)
            }
        }
    }

    // 历史记录弹窗
    if (showHistory) {
        AlertDialog(
            onDismissRequest = { showHistory = false },
            title = { Text(s.historyTitle) },
            text = {
                if (history.isEmpty()) {
                    Text(
                        s.historyEmpty,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                } else {
                    LazyColumn(
                        modifier = Modifier.fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        items(history) { item ->
                            Text(
                                text = item,
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clip(RoundedCornerShape(8.dp))
                                    .clickable {
                                        val parts = item.split(" = ")
                                        if (parts.isNotEmpty()) {
                                            viewModel.useResultAsExpression()
                                        }
                                    }
                                    .background(MaterialTheme.colorScheme.surfaceVariant)
                                    .padding(12.dp),
                                style = MaterialTheme.typography.bodyMedium
                            )
                        }
                    }
                }
            },
            confirmButton = {
                Row {
                    if (history.isNotEmpty()) {
                        TextButton(onClick = { viewModel.clearHistory() }) {
                            Text(s.clearHistory, color = MaterialTheme.colorScheme.error)
                        }
                    }
                    TextButton(onClick = { showHistory = false }) {
                        Text(s.cancel)
                    }
                }
            }
        )
    }
}

/**
 * 计算器按钮颜色
 */
data class CalculatorColors(
    val numberBg: Color,
    val numberText: Color,
    val operatorBg: Color,
    val operatorText: Color,
    val functionBg: Color,
    val functionText: Color,
    val equalsBg: Color,
    val equalsText: Color
)

/**
 * 计算器按钮组件
 */
@Composable
fun CalcButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    bgColor: Color = Color.White,
    textColor: Color = Color.Black
) {
    Box(
        modifier = modifier
            .height(60.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(bgColor)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = text,
            fontSize = 22.sp,
            fontWeight = FontWeight.Medium,
            color = textColor
        )
    }
}
