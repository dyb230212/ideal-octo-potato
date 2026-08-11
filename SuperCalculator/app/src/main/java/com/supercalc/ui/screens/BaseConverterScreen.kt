package com.supercalc.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.supercalc.data.BaseConverter
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel

/**
 * 进制转换屏幕
 * 常用进制 + 自定义任意进制（2-36）
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BaseConverterScreen() {
    val converter = remember { BaseConverter() }
    val viewModel: CalculatorViewModel = viewModel()
    val language by viewModel.language.collectAsState()
    val s = I18n.stringsFor(language)

    var inputValue by remember { mutableStateOf("") }
    var fromBase by remember { mutableStateOf(10) }
    var toBase by remember { mutableStateOf(2) }
    var result by remember { mutableStateOf("") }
    var errorMessage by remember { mutableStateOf("") }
    var customFrom by remember { mutableStateOf("") }
    var customTo by remember { mutableStateOf("") }

    val commonBases = listOf(2, 8, 10, 16)

    val effectiveFrom = fromBase
    val effectiveTo = toBase

    LaunchedEffect(inputValue, effectiveFrom, effectiveTo) {
        if (inputValue.isNotEmpty()) {
            try {
                result = converter.convert(inputValue, effectiveFrom, effectiveTo)
                errorMessage = ""
            } catch (e: Exception) {
                result = ""
                errorMessage = e.message ?: s.error
            }
        } else {
            result = ""
            errorMessage = ""
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Text(
            text = s.baseTitle,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold
        )

        // 输入区域
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(s.fromBase, style = MaterialTheme.typography.labelMedium)
                Spacer(modifier = Modifier.height(6.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    commonBases.forEach { base ->
                        FilterChip(
                            selected = fromBase == base && customFrom.isBlank(),
                            onClick = { fromBase = base; customFrom = "" },
                            label = { Text("$base", fontSize = 12.sp) },
                            modifier = Modifier.weight(1f)
                        )
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text(s.customBase, style = MaterialTheme.typography.bodySmall)
                    OutlinedTextField(
                        value = customFrom,
                        onValueChange = {
                            customFrom = it.filter { ch -> ch.isDigit() }.take(2)
                            customFrom.toIntOrNull()?.let { b ->
                                if (b in 2..36) fromBase = b
                            }
                        },
                        modifier = Modifier.width(80.dp),
                        singleLine = true,
                        label = { Text("2-36", fontSize = 10.sp) }
                    )
                }
                Spacer(modifier = Modifier.height(12.dp))
                OutlinedTextField(
                    value = inputValue,
                    onValueChange = { inputValue = it.uppercase() },
                    label = { Text(s.inputNumber) },
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                    isError = errorMessage.isNotEmpty(),
                    supportingText = {
                        if (errorMessage.isNotEmpty()) {
                            Text(errorMessage, color = MaterialTheme.colorScheme.error)
                        }
                    }
                )
            }
        }

        // 交换按钮
        Box(
            modifier = Modifier.fillMaxWidth(),
            contentAlignment = Alignment.Center
        ) {
            FilledTonalButton(
                onClick = {
                    val temp = fromBase
                    fromBase = toBase
                    toBase = temp
                    inputValue = result
                }
            ) {
                Text(s.swap)
            }
        }

        // 结果区域
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(s.toBase, style = MaterialTheme.typography.labelMedium)
                Spacer(modifier = Modifier.height(6.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    commonBases.forEach { base ->
                        FilterChip(
                            selected = toBase == base && customTo.isBlank(),
                            onClick = { toBase = base; customTo = "" },
                            label = { Text("$base", fontSize = 12.sp) },
                            modifier = Modifier.weight(1f)
                        )
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text(s.customBase, style = MaterialTheme.typography.bodySmall)
                    OutlinedTextField(
                        value = customTo,
                        onValueChange = {
                            customTo = it.filter { ch -> ch.isDigit() }.take(2)
                            customTo.toIntOrNull()?.let { b ->
                                if (b in 2..36) toBase = b
                            }
                        },
                        modifier = Modifier.width(80.dp),
                        singleLine = true,
                        label = { Text("2-36", fontSize = 10.sp) }
                    )
                }
                Spacer(modifier = Modifier.height(16.dp))
                Text(
                    text = result.ifEmpty { "0" },
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.primary
                )
            }
        }

        // 快速转换表
        if (inputValue.isNotEmpty() && errorMessage.isEmpty()) {
            Text(
                text = s.baseComparison,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.SemiBold
            )

            Card(
                colors = CardDefaults.cardColors(
                    containerColor = MaterialTheme.colorScheme.surface
                )
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    val quickResults = try {
                        converter.quickConvert(inputValue, effectiveFrom)
                    } catch (e: Exception) {
                        emptyMap()
                    }

                    quickResults.forEach { (base, value) ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 6.dp),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(
                                "$base",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                value,
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium
                            )
                        }
                        if (base != 16) {
                            Divider(modifier = Modifier.padding(vertical = 4.dp))
                        }
                    }
                }
            }
        }

        // 位运算区域
        val shiftLeftResult = if (effectiveFrom == 2 && inputValue.isNotEmpty() && errorMessage.isEmpty()) {
            try { converter.shiftLeft(inputValue, 2, 1) } catch (e: Exception) { "-" }
        } else { "-" }
        val shiftRightResult = if (effectiveFrom == 2 && inputValue.isNotEmpty() && errorMessage.isEmpty()) {
            try { converter.shiftRight(inputValue, 2, 1) } catch (e: Exception) { "-" }
        } else { "-" }

        if (effectiveFrom == 2 && inputValue.isNotEmpty() && errorMessage.isEmpty()) {
            Text(
                text = s.bitOps,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.SemiBold
            )

            Card(
                colors = CardDefaults.cardColors(
                    containerColor = MaterialTheme.colorScheme.surface
                )
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(s.shiftLeft, style = MaterialTheme.typography.bodyMedium)
                        Text(
                            shiftLeftResult,
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(s.shiftRight, style = MaterialTheme.typography.bodyMedium)
                        Text(
                            shiftRightResult,
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                }
            }
        }
    }
}
