package com.supercalc

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.tooling.preview.Preview
import androidx.lifecycle.viewmodel.compose.viewModel
import com.supercalc.ui.screens.*
import com.supercalc.ui.theme.SuperCalculatorTheme
import com.supercalc.util.I18n
import com.supercalc.viewmodel.CalculatorViewModel

@OptIn(ExperimentalMaterial3Api::class)
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            CalculatorApp()
        }
    }
}

// 底部导航项
sealed class Screen(val route: String, val icon: ImageVector) {
    object Basic : Screen("basic", Icons.Default.Calculate)
    object Scientific : Screen("scientific", Icons.Default.Science)
    object Plot : Screen("plot", Icons.Default.ShowChart)
    object Equation : Screen("equation", Icons.Default.Functions)
    object Unit : Screen("unit", Icons.Default.SwapHoriz)
    object Base : Screen("base", Icons.Default.Code)
}

@Composable
@OptIn(ExperimentalMaterial3Api::class)
fun CalculatorApp() {
    val viewModel: CalculatorViewModel = viewModel()
    val isDarkMode by viewModel.isDarkMode.collectAsState()
    val language by viewModel.language.collectAsState()

    val strings = I18n.stringsFor(language)

    SuperCalculatorTheme(darkTheme = isDarkMode) {
        var selectedTab by remember { mutableIntStateOf(0) }

        val screens = listOf(
            Screen.Basic,
            Screen.Scientific,
            Screen.Plot,
            Screen.Equation,
            Screen.Unit,
            Screen.Base
        )

        val titles = listOf(
            strings.navBasic,
            strings.navScientific,
            strings.navPlot,
            strings.navEquation,
            strings.navUnit,
            strings.navBase
        )

        Scaffold(
            topBar = {
                TopAppBar(
                    title = { Text(titles[selectedTab]) },
                    actions = {
                        // 语言切换
                        IconButton(onClick = { viewModel.toggleLanguage() }) {
                            Text(
                                text = if (language.code == "zh") "EN" else "中",
                                style = MaterialTheme.typography.titleSmall,
                                color = MaterialTheme.colorScheme.onPrimary
                            )
                        }
                        // 深色模式切换
                        IconButton(onClick = { viewModel.toggleDarkMode() }) {
                            Icon(
                                imageVector = if (isDarkMode) Icons.Default.LightMode
                                else Icons.Default.DarkMode,
                                contentDescription = strings.themeToggle
                            )
                        }
                    },
                    colors = TopAppBarDefaults.topAppBarColors(
                        containerColor = MaterialTheme.colorScheme.primary,
                        titleContentColor = MaterialTheme.colorScheme.onPrimary,
                        actionIconContentColor = MaterialTheme.colorScheme.onPrimary
                    )
                )
            },
            bottomBar = {
                NavigationBar {
                    screens.forEachIndexed { index, screen ->
                        NavigationBarItem(
                            icon = {
                                Icon(
                                    imageVector = screen.icon,
                                    contentDescription = titles[index]
                                )
                            },
                            label = { Text(titles[index]) },
                            selected = selectedTab == index,
                            onClick = { selectedTab = index }
                        )
                    }
                }
            }
        ) { innerPadding ->
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding)
            ) {
                when (selectedTab) {
                    0 -> BasicCalculatorScreen(viewModel)
                    1 -> ScientificCalculatorScreen(viewModel)
                    2 -> FunctionPlotScreen()
                    3 -> EquationSolverScreen()
                    4 -> UnitConverterScreen()
                    5 -> BaseConverterScreen()
                }
            }
        }
    }
}

@Preview(showBackground = true)
@Composable
fun DefaultPreview() {
    SuperCalculatorTheme {
        CalculatorApp()
    }
}
