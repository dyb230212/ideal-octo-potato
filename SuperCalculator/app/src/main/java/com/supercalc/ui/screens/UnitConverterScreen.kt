package com.supercalc.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.supercalc.data.UnitConverter
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel

/**
 * 单位换算屏幕
 * 100大类计量单位换算
 */
@Composable
fun UnitConverterScreen() {
    val converter = remember { UnitConverter() }
    val categories = converter.categoryList
    val viewModel: CalculatorViewModel = viewModel()
    val language by viewModel.language.collectAsState()
    val s = I18n.stringsFor(language)

    var selectedCategoryId by remember { mutableStateOf("length") }
    var fromUnitId by remember { mutableStateOf("meter") }
    var toUnitId by remember { mutableStateOf("kilometer") }
    var inputValue by remember { mutableStateOf("") }
    var result by remember { mutableStateOf("") }
    var showCategoryPicker by remember { mutableStateOf(false) }
    var showFromPicker by remember { mutableStateOf(false) }
    var showToPicker by remember { mutableStateOf(false) }

    val selectedCategory = categories.find { it.id == selectedCategoryId }
    val units = selectedCategory?.units ?: emptyList()

    fun categoryName(category: UnitConverter.UnitCategory): String {
        return if (language.code == "en") {
            s.categoryEn(category.id) ?: category.nameKey
        } else {
            category.nameKey
        }
    }

    LaunchedEffect(inputValue, fromUnitId, toUnitId, selectedCategoryId) {
        if (inputValue.isNotEmpty()) {
            try {
                val value = inputValue.toDouble()
                val converted = converter.convert(selectedCategoryId, value, fromUnitId, toUnitId)
                result = formatNumber(converted)
            } catch (e: Exception) {
                result = s.error
            }
        } else {
            result = ""
        }
    }

    LaunchedEffect(selectedCategoryId) {
        val cat = categories.find { it.id == selectedCategoryId }
        if (cat != null && cat.units.size >= 2) {
            fromUnitId = cat.units[0].id
            toUnitId = cat.units[1].id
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
            text = s.unitTitle,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold
        )

        Card(
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showCategoryPicker = true },
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(s.category, style = MaterialTheme.typography.bodyLarge)
                Text(
                    selectedCategory?.let { categoryName(it) } ?: s.selectCategory,
                    color = MaterialTheme.colorScheme.primary,
                    fontWeight = FontWeight.Medium
                )
            }
        }

        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            )
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    OutlinedTextField(
                        value = inputValue,
                        onValueChange = { inputValue = it },
                        label = { Text(s.inputValue) },
                        modifier = Modifier.weight(1f),
                        singleLine = true
                    )
                    Spacer(modifier = Modifier.width(12.dp))
                    TextButton(onClick = { showFromPicker = true }) {
                        Text(
                            units.find { it.id == fromUnitId }?.name ?: s.selectUnit,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))

                Box(
                    modifier = Modifier.fillMaxWidth(),
                    contentAlignment = Alignment.Center
                ) {
                    FilledTonalButton(
                        onClick = {
                            val temp = fromUnitId
                            fromUnitId = toUnitId
                            toUnitId = temp
                        }
                    ) {
                        Text(s.swap)
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = result.ifEmpty { "0" },
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.weight(1f)
                    )
                    TextButton(onClick = { showToPicker = true }) {
                        Text(
                            units.find { it.id == toUnitId }?.name ?: s.selectUnit,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                }
            }
        }

        Text(
            text = s.commonUnits,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.SemiBold
        )

        LazyColumn(
            verticalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.weight(1f)
        ) {
            items(units.take(8)) { unit ->
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(
                        containerColor = MaterialTheme.colorScheme.surfaceVariant
                    )
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(12.dp),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(unit.name, style = MaterialTheme.typography.bodyMedium)
                        val commonValue = if (inputValue.isNotEmpty()) {
                            try {
                                val value = inputValue.toDouble()
                                formatNumber(converter.convert(selectedCategoryId, value, fromUnitId, unit.id))
                            } catch (e: Exception) {
                                "-"
                            }
                        } else {
                            "-"
                        }
                        Text(
                            commonValue,
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                }
            }
        }
    }

    if (showCategoryPicker) {
        AlertDialog(
            onDismissRequest = { showCategoryPicker = false },
            title = { Text(s.selectCategory) },
            text = {
                LazyColumn(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    items(categories) { category ->
                        Text(
                            text = categoryName(category),
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    selectedCategoryId = category.id
                                    showCategoryPicker = false
                                }
                                .padding(12.dp)
                                .clip(RoundedCornerShape(8.dp))
                                .background(
                                    if (category.id == selectedCategoryId)
                                        MaterialTheme.colorScheme.primaryContainer
                                    else
                                        Color.Transparent
                                ),
                            color = if (category.id == selectedCategoryId)
                                MaterialTheme.colorScheme.primary
                            else
                                MaterialTheme.colorScheme.onSurface
                        )
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showCategoryPicker = false }) {
                    Text(s.cancel)
                }
            }
        )
    }

    if (showFromPicker || showToPicker) {
        AlertDialog(
            onDismissRequest = {
                showFromPicker = false
                showToPicker = false
            },
            title = { Text(s.selectUnit) },
            text = {
                LazyColumn(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    items(units) { unit ->
                        val selected = if (showFromPicker) unit.id == fromUnitId else unit.id == toUnitId
                        Text(
                            text = unit.name,
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    if (showFromPicker) {
                                        fromUnitId = unit.id
                                    } else {
                                        toUnitId = unit.id
                                    }
                                    showFromPicker = false
                                    showToPicker = false
                                }
                                .padding(12.dp)
                                .clip(RoundedCornerShape(8.dp))
                                .background(
                                    if (selected)
                                        MaterialTheme.colorScheme.primaryContainer
                                    else
                                        Color.Transparent
                                ),
                            color = if (selected)
                                MaterialTheme.colorScheme.primary
                            else
                                MaterialTheme.colorScheme.onSurface
                        )
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    showFromPicker = false
                    showToPicker = false
                }) {
                    Text(s.cancel)
                }
            }
        )
    }
}

private fun formatNumber(value: Double): String {
    return if (value == value.toLong().toDouble()) {
        value.toLong().toString()
    } else {
        String.format("%.6f", value).trimEnd('0').trimEnd('.')
    }
}
