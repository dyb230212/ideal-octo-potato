package com.supercalc.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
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
 * 科学计算器屏幕
 * 分页：三角 / 双曲 / 对数 / 其他
 */
@Composable
fun ScientificCalculatorScreen(
    viewModel: CalculatorViewModel = viewModel()
) {
    val expression by viewModel.expression.collectAsState()
    val result by viewModel.result.collectAsState()
    val showError by viewModel.showError.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    val isDarkMode by viewModel.isDarkMode.collectAsState()
    val angleMode by viewModel.angleMode.collectAsState()
    val language by viewModel.language.collectAsState()

    val s = I18n.stringsFor(language)

    var currentPage by remember { mutableStateOf(0) }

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
            .padding(8.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        // 显示区域
        Card(
            modifier = Modifier
                .fillMaxWidth()
                .weight(0.8f),
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surface
            ),
            shape = RoundedCornerShape(12.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(12.dp),
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.Bottom
            ) {
                Text(
                    text = expression.ifEmpty { "0" },
                    style = MaterialTheme.typography.titleLarge,
                    color = if (showError) MaterialTheme.colorScheme.error
                    else MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.End,
                    modifier = Modifier.fillMaxWidth()
                )
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = if (showError) errorMessage else result.ifEmpty { "0" },
                    style = MaterialTheme.typography.headlineMedium,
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

        // 模式切换
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            TextButton(onClick = { viewModel.toggleAngleMode() }) {
                Text(
                    text = if (angleMode.name == "RADIAN") s.rad else s.deg,
                    color = MaterialTheme.colorScheme.primary,
                    fontSize = 12.sp
                )
            }
            TextButton(onClick = { viewModel.clear() }) {
                Text(s.clear, color = MaterialTheme.colorScheme.error, fontSize = 12.sp)
            }
        }

        // 科学函数分页
        ScrollableTabRow(
            selectedTabIndex = currentPage,
            containerColor = Color.Transparent,
            modifier = Modifier.fillMaxWidth()
        ) {
            listOf(s.tabTrig, s.tabHyper, s.tabLog, s.tabOther).forEachIndexed { index, label ->
                Tab(
                    selected = currentPage == index,
                    onClick = { currentPage = index },
                    text = { Text(label, fontSize = 12.sp) }
                )
            }
        }

        // 科学函数按钮区
        when (currentPage) {
            0 -> TrigFunctions(viewModel, colors, s)
            1 -> HyperFunctions(viewModel, colors, s)
            2 -> LogFunctions(viewModel, colors, s)
            3 -> OtherFunctions(viewModel, colors, s)
        }

        // 数字和运算符区域
        Column(
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                SmallCalcButton("(", { viewModel.input("(") }, colors, Modifier.weight(1f))
                SmallCalcButton(")", { viewModel.input(")") }, colors, Modifier.weight(1f))
                SmallCalcButton("⌫", { viewModel.backspace() }, colors, Modifier.weight(1f), isFunction = true)
                SmallCalcButton("÷", { viewModel.input("÷") }, colors, Modifier.weight(1f), isOperator = true)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                SmallCalcButton("7", { viewModel.input("7") }, colors, Modifier.weight(1f))
                SmallCalcButton("8", { viewModel.input("8") }, colors, Modifier.weight(1f))
                SmallCalcButton("9", { viewModel.input("9") }, colors, Modifier.weight(1f))
                SmallCalcButton("×", { viewModel.input("×") }, colors, Modifier.weight(1f), isOperator = true)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                SmallCalcButton("4", { viewModel.input("4") }, colors, Modifier.weight(1f))
                SmallCalcButton("5", { viewModel.input("5") }, colors, Modifier.weight(1f))
                SmallCalcButton("6", { viewModel.input("6") }, colors, Modifier.weight(1f))
                SmallCalcButton("-", { viewModel.input("-") }, colors, Modifier.weight(1f), isOperator = true)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                SmallCalcButton("1", { viewModel.input("1") }, colors, Modifier.weight(1f))
                SmallCalcButton("2", { viewModel.input("2") }, colors, Modifier.weight(1f))
                SmallCalcButton("3", { viewModel.input("3") }, colors, Modifier.weight(1f))
                SmallCalcButton("+", { viewModel.input("+") }, colors, Modifier.weight(1f), isOperator = true)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                SmallCalcButton("0", { viewModel.input("0") }, colors, Modifier.weight(1f))
                SmallCalcButton(".", { viewModel.input(".") }, colors, Modifier.weight(1f))
                SmallCalcButton("^", { viewModel.input("^") }, colors, Modifier.weight(1f), isFunction = true)
                SmallCalcButton("=", { viewModel.calculate() }, colors, Modifier.weight(1f), isEquals = true)
            }
        }
    }
}

@Composable
private fun TrigFunctions(viewModel: CalculatorViewModel, colors: CalculatorColors, s: com.supercalc.util.AppStrings) {
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcSin, { viewModel.inputFunction("sin") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCos, { viewModel.inputFunction("cos") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcTan, { viewModel.inputFunction("tan") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCot, { viewModel.inputFunction("cot") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcSec, { viewModel.inputFunction("sec") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCsc, { viewModel.inputFunction("csc") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAsin, { viewModel.inputFunction("arcsin") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAcos, { viewModel.inputFunction("arccos") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcAtan, { viewModel.inputFunction("arctan") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAcot, { viewModel.inputFunction("arccot") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAsec, { viewModel.inputFunction("arcsec") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAcsc, { viewModel.inputFunction("arccsc") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcPi, { viewModel.insertConstant("π") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcE, { viewModel.insertConstant("e") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcG, { viewModel.insertConstant("9.80665") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton("∓", { viewModel.input("∓") }, colors, Modifier.weight(1f), isFunction = true)
    }
}

@Composable
private fun HyperFunctions(viewModel: CalculatorViewModel, colors: CalculatorColors, s: com.supercalc.util.AppStrings) {
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcSinh, { viewModel.inputFunction("sinh") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCosh, { viewModel.inputFunction("cosh") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcTanh, { viewModel.inputFunction("tanh") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCoth, { viewModel.inputFunction("coth") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcSech, { viewModel.inputFunction("sech") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCsch, { viewModel.inputFunction("csch") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAsinh, { viewModel.inputFunction("arsinh") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcAcosh, { viewModel.inputFunction("arcosh") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcAtanh, { viewModel.inputFunction("artanh") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcComb, { viewModel.inputBinaryFunction("c") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcPerm, { viewModel.inputBinaryFunction("p") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton("n!", { viewModel.inputFunction("fact") }, colors, Modifier.weight(1f), isFunction = true)
    }
}

@Composable
private fun LogFunctions(viewModel: CalculatorViewModel, colors: CalculatorColors, s: com.supercalc.util.AppStrings) {
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcLn, { viewModel.inputFunction("ln") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcLog, { viewModel.inputFunction("log") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcLog2, { viewModel.inputFunction("log2") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton("10ˣ", { viewModel.input("10^") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton("2ˣ", { viewModel.input("2^") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcExp, { viewModel.inputFunction("exp") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcSqrt, { viewModel.inputFunction("sqrt") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcNRoot, { viewModel.inputBinaryFunction("nroot") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcSquare, { viewModel.input("^2") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCube, { viewModel.input("^3") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcRecip, { viewModel.reciprocal() }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcLogBase, { viewModel.inputBinaryFunction("logb") }, colors, Modifier.weight(1f), isFunction = true)
    }
}

@Composable
private fun OtherFunctions(viewModel: CalculatorViewModel, colors: CalculatorColors, s: com.supercalc.util.AppStrings) {
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcAbs, { viewModel.inputFunction("abs") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcFloor, { viewModel.inputFunction("floor") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcCeil, { viewModel.inputFunction("ceil") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcFrac, { viewModel.inputFunction("frac") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcMod, { viewModel.input(" mod ") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcFact, { viewModel.input("!") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcSubfact, { viewModel.inputFunction("subfact") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcGcd, { viewModel.inputBinaryFunction("gcd") }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcLcm, { viewModel.inputBinaryFunction("lcm") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcPhi, { viewModel.inputFunction("phi") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcSum, { viewModel.inputSum() }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcProd, { viewModel.inputProd() }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcIntegral, { viewModel.inputDefint() }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcLimit, { viewModel.inputLimit() }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcDiff, { viewModel.inputDiff() }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton("±", { viewModel.negate() }, colors, Modifier.weight(1f), isFunction = true)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        SmallCalcButton(s.funcAnd, { viewModel.inputBinaryFunction("and") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcOr, { viewModel.inputBinaryFunction("or") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcXor, { viewModel.inputBinaryFunction("xor") }, colors, Modifier.weight(1f), isFunction = true)
        SmallCalcButton(s.funcNot, { viewModel.inputFunction("not") }, colors, Modifier.weight(1f), isFunction = true)
    }
}

@Composable
fun SmallCalcButton(
    text: String,
    onClick: () -> Unit,
    colors: CalculatorColors,
    modifier: Modifier = Modifier,
    isOperator: Boolean = false,
    isFunction: Boolean = false,
    isEquals: Boolean = false
) {
    val bgColor = when {
        isEquals -> colors.equalsBg
        isOperator -> colors.operatorBg
        isFunction -> colors.functionBg
        else -> colors.numberBg
    }
    val textColor = when {
        isEquals -> colors.equalsText
        isOperator -> colors.operatorText
        isFunction -> colors.functionText
        else -> colors.numberText
    }

    Box(
        modifier = modifier
            .height(40.dp)
            .clip(RoundedCornerShape(10.dp))
            .background(bgColor)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = text,
            fontSize = 14.sp,
            fontWeight = FontWeight.Medium,
            color = textColor
        )
    }
}
