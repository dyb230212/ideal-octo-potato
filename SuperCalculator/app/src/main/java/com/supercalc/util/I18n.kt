package com.supercalc.util

import androidx.compose.runtime.staticCompositionLocalOf

/**
 * 中英双语支持框架
 * 通过 CompositionLocal 在运行时切换语言
 */
enum class Language(val code: String) {
    ZH("zh"), EN("en")
}

interface AppStrings {
    val langName: String

    // 导航
    val navBasic: String
    val navScientific: String
    val navPlot: String
    val navEquation: String
    val navUnit: String
    val navBase: String

    // 通用
    val clear: String
    val backspace: String
    val equals: String
    val history: String
    val settings: String
    val historyTitle: String
    val historyEmpty: String
    val clearHistory: String
    val cancel: String
    val themeToggle: String
    val languageToggle: String
    val error: String
    val computeError: String

    // 模式
    val rad: String
    val deg: String
    val angleMode: String

    // 科学计算器
    val tabTrig: String
    val tabLog: String
    val tabHyper: String
    val tabOther: String
    val funcSin: String
    val funcCos: String
    val funcTan: String
    val funcCot: String
    val funcSec: String
    val funcCsc: String
    val funcAsin: String
    val funcAcos: String
    val funcAtan: String
    val funcAcot: String
    val funcAsec: String
    val funcAcsc: String
    val funcSinh: String
    val funcCosh: String
    val funcTanh: String
    val funcCoth: String
    val funcSech: String
    val funcCsch: String
    val funcAsinh: String
    val funcAcosh: String
    val funcAtanh: String
    val funcLn: String
    val funcLog: String
    val funcLog2: String
    val funcLogBase: String
    val funcExp: String
    val funcSqrt: String
    val funcNRoot: String
    val funcSquare: String
    val funcCube: String
    val funcRecip: String
    val funcAbs: String
    val funcFloor: String
    val funcCeil: String
    val funcFrac: String
    val funcMod: String
    val funcFact: String
    val funcSubfact: String
    val funcComb: String
    val funcPerm: String
    val funcGcd: String
    val funcLcm: String
    val funcPhi: String
    val funcSum: String
    val funcProd: String
    val funcIntegral: String
    val funcLimit: String
    val funcDiff: String
    val funcPi: String
    val funcE: String
    val funcG: String
    val funcAnd: String
    val funcOr: String
    val funcXor: String
    val funcNot: String

    // 普通计算器
    val percent: String

    // 单位换算
    val unitTitle: String
    val category: String
    val selectCategory: String
    val inputValue: String
    val swap: String
    val commonUnits: String
    val selectUnit: String
    val result: String

    // 进制转换
    val baseTitle: String
    val fromBase: String
    val toBase: String
    val inputNumber: String
    val baseComparison: String
    val bitOps: String
    val shiftLeft: String
    val shiftRight: String
    val customBase: String

    // 函数绘图
    val plotTitle: String
    val plotEnterFunction: String
    val plotXmin: String
    val plotXmax: String
    val plotDraw: String
    val plotReset: String
    val plotClear: String
    val plotCommon: String
    val plotAddFunction: String
    val plotRemove: String
    val plotIntersections: String
    val plotZoomIn: String
    val plotZoomOut: String
    val plotNoData: String
    val plotError: String

    // 解方程
    val equationTitle: String
    val eqLinearOne: String
    val eqQuadratic: String
    val eqLinearTwo: String
    val eqLinearThree: String
    val eqNumeric: String
    val eqSolve: String
    val eqSolution: String
    val eqSteps: String
    val eqFirstEquation: String
    val eqSecondEquation: String
    val eqThirdEquation: String
    val eqEquationForm: String
    val eqSystemForm: String
    val eqExpression: String
    val eqInitialGuess: String
    val eqNoSolution: String
    val eqUnknownType: String

    // 类别英文名映射（id -> 英文）
    fun categoryEn(id: String): String?
}

class ZhStrings : AppStrings {
    override val langName = "中文"
    override val navBasic = "普通"
    override val navScientific = "科学"
    override val navPlot = "绘图"
    override val navEquation = "解方程"
    override val navUnit = "单位换算"
    override val navBase = "进制转换"

    override val clear = "AC"
    override val backspace = "退格"
    override val equals = "="
    override val history = "历史"
    override val settings = "设置"
    override val historyTitle = "计算历史"
    override val historyEmpty = "暂无历史记录"
    override val clearHistory = "清空历史"
    override val cancel = "取消"
    override val themeToggle = "切换主题"
    override val languageToggle = "切换语言"
    override val error = "错误"
    override val computeError = "计算错误"

    override val rad = "RAD"
    override val deg = "DEG"
    override val angleMode = "角度/弧度"

    override val tabTrig = "三角"
    override val tabLog = "对数"
    override val tabHyper = "双曲"
    override val tabOther = "其他"

    override val funcSin = "sin"
    override val funcCos = "cos"
    override val funcTan = "tan"
    override val funcCot = "cot"
    override val funcSec = "sec"
    override val funcCsc = "csc"
    override val funcAsin = "asin"
    override val funcAcos = "acos"
    override val funcAtan = "atan"
    override val funcAcot = "acot"
    override val funcAsec = "asec"
    override val funcAcsc = "acsc"
    override val funcSinh = "sinh"
    override val funcCosh = "cosh"
    override val funcTanh = "tanh"
    override val funcCoth = "coth"
    override val funcSech = "sech"
    override val funcCsch = "csch"
    override val funcAsinh = "asinh"
    override val funcAcosh = "acosh"
    override val funcAtanh = "atanh"
    override val funcLn = "ln"
    override val funcLog = "log"
    override val funcLog2 = "log₂"
    override val funcLogBase = "logₐ"
    override val funcExp = "eˣ"
    override val funcSqrt = "√"
    override val funcNRoot = "ⁿ√"
    override val funcSquare = "x²"
    override val funcCube = "x³"
    override val funcRecip = "1/x"
    override val funcAbs = "|x|"
    override val funcFloor = "⌊x⌋"
    override val funcCeil = "⌈x⌉"
    override val funcFrac = "{}"
    override val funcMod = "mod"
    override val funcFact = "x!"
    override val funcSubfact = "!n"
    override val funcComb = "nCr"
    override val funcPerm = "nPr"
    override val funcGcd = "gcd"
    override val funcLcm = "lcm"
    override val funcPhi = "φ(n)"
    override val funcSum = "∑"
    override val funcProd = "∏"
    override val funcIntegral = "∫"
    override val funcLimit = "lim"
    override val funcDiff = "d/dx"
    override val funcPi = "π"
    override val funcE = "e"
    override val funcG = "g"
    override val funcAnd = "∧"
    override val funcOr = "∨"
    override val funcXor = "⊕"
    override val funcNot = "¬"

    override val percent = "%"

    override val unitTitle = "单位换算"
    override val category = "类别"
    override val selectCategory = "选择类别"
    override val inputValue = "输入数值"
    override val swap = "⇅ 交换"
    override val commonUnits = "常用单位"
    override val selectUnit = "选择单位"
    override val result = "结果"

    override val baseTitle = "进制转换"
    override val fromBase = "原进制"
    override val toBase = "目标进制"
    override val inputNumber = "输入数值"
    override val baseComparison = "各进制对照"
    override val bitOps = "位运算"
    override val shiftLeft = "左移1位"
    override val shiftRight = "右移1位"
    override val customBase = "自定义进制"

    override val plotTitle = "函数绘图"
    override val plotEnterFunction = "输入函数 f(x)"
    override val plotXmin = "x最小"
    override val plotXmax = "x最大"
    override val plotDraw = "绘图"
    override val plotReset = "重置"
    override val plotClear = "清图"
    override val plotCommon = "常用函数"
    override val plotAddFunction = "添加函数"
    override val plotRemove = "删除"
    override val plotIntersections = "交点标注"
    override val plotZoomIn = "放大"
    override val plotZoomOut = "缩小"
    override val plotNoData = "输入函数表达式并点击绘图"
    override val plotError = "绘图错误"

    override val equationTitle = "解方程"
    override val eqLinearOne = "一元一次"
    override val eqQuadratic = "一元二次"
    override val eqLinearTwo = "二元一次"
    override val eqLinearThree = "三元一次"
    override val eqNumeric = "数值求解"
    override val eqSolve = "求解"
    override val eqSolution = "解"
    override val eqSteps = "解题步骤"
    override val eqFirstEquation = "第一个方程"
    override val eqSecondEquation = "第二个方程"
    override val eqThirdEquation = "第三个方程"
    override val eqEquationForm = "方程形式"
    override val eqSystemForm = "方程组形式"
    override val eqExpression = "表达式 f(x)"
    override val eqInitialGuess = "初始值 x₀"
    override val eqNoSolution = "无解"
    override val eqUnknownType = "未知方程类型"

    override fun categoryEn(id: String): String? = when (id) {
        "time" -> "Time"; "length" -> "Length"; "area" -> "Area"; "volume" -> "Volume"
        "angle" -> "Plane Angle"; "solid_angle" -> "Solid Angle"
        "angular_velocity" -> "Angular Velocity"; "speed" -> "Speed"
        "acceleration" -> "Acceleration"; "angular_acceleration" -> "Angular Acceleration"
        "curvature" -> "Curvature"; "distance_astronomy" -> "Astronomical Distance"
        "arc_length" -> "Arc Length"; "azimuth" -> "Azimuth"
        "mass" -> "Mass"; "weight" -> "Weight"; "force" -> "Force"
        "pressure" -> "Pressure"; "momentum" -> "Momentum"; "impulse" -> "Impulse"
        "torque" -> "Torque"; "moment_of_inertia" -> "Moment of Inertia"
        "work" -> "Work"; "energy" -> "Energy"; "power" -> "Power"
        "density" -> "Density"; "specific_gravity" -> "Specific Gravity"
        "viscosity" -> "Viscosity"; "surface_tension" -> "Surface Tension"
        "elastic_modulus" -> "Elastic Modulus"; "stress" -> "Stress"; "strain" -> "Strain"
        "temperature" -> "Thermodynamic Temperature"; "celsius_temp" -> "Celsius Temperature"
        "heat" -> "Heat"; "heat_capacity" -> "Heat Capacity"
        "specific_heat" -> "Specific Heat"; "thermal_conductivity" -> "Thermal Conductivity"
        "thermal_expansion" -> "Thermal Expansion"; "enthalpy" -> "Enthalpy"
        "entropy" -> "Entropy"
        "current" -> "Electric Current"; "voltage" -> "Voltage"; "charge" -> "Electric Charge"
        "resistance" -> "Resistance"; "conductance" -> "Conductance"
        "capacitance" -> "Capacitance"; "inductance" -> "Inductance"
        "electric_field" -> "Electric Field"; "electric_flux" -> "Electric Flux"
        "magnetic_flux_density" -> "Magnetic Flux Density"; "magnetic_flux" -> "Magnetic Flux"
        "magnetic_field_strength" -> "Magnetic Field Strength"; "resistivity" -> "Resistivity"
        "permittivity" -> "Permittivity"; "permeability" -> "Permeability"
        "electric_power" -> "Electric Power"; "radiation_intensity" -> "Radiation Intensity"
        "luminous_intensity" -> "Luminous Intensity"; "luminous_flux" -> "Luminous Flux"
        "illuminance" -> "Illuminance"; "luminance" -> "Luminance"; "exposure" -> "Exposure"
        "refractive_index" -> "Refractive Index"; "wavelength" -> "Wavelength"
        "transmittance" -> "Transmittance"
        "frequency" -> "Frequency"; "period" -> "Period"; "sound_pressure" -> "Sound Pressure"
        "sound_intensity" -> "Sound Intensity"; "sound_level" -> "Sound Level"
        "damping" -> "Damping"; "wave_speed" -> "Wave Speed"
        "amount_of_substance" -> "Amount of Substance"; "molar_concentration" -> "Molar Concentration"
        "mass_concentration" -> "Mass Concentration"; "mass_fraction" -> "Mass Fraction"
        "volume_fraction" -> "Volume Fraction"; "solubility" -> "Solubility"
        "ph" -> "pH"; "reaction_rate" -> "Reaction Rate"; "normality" -> "Normality"
        "diffusion" -> "Diffusion"
        "atmospheric_pressure" -> "Atmospheric Pressure"; "rainfall" -> "Rainfall"
        "wind_speed" -> "Wind Speed"; "tide_level" -> "Tide Level"; "magnitude" -> "Magnitude"
        "sunshine_duration" -> "Sunshine Duration"; "altitude" -> "Altitude"
        "flow_rate" -> "Flow Rate"; "rotational_speed" -> "Rotational Speed"
        "load_capacity" -> "Load Capacity"; "floor_area_ratio" -> "Floor Area Ratio"
        "electricity_consumption" -> "Electricity Consumption"; "fuel_consumption" -> "Fuel Consumption"
        "moisture_content" -> "Moisture Content"; "depreciation_rate" -> "Depreciation Rate"
        "heart_rate" -> "Heart Rate"; "pixel_density" -> "Pixel Density"
        else -> null
    }
}

class EnStrings : AppStrings {
    override val langName = "English"
    override val navBasic = "Basic"
    override val navScientific = "Scientific"
    override val navPlot = "Plot"
    override val navEquation = "Equation"
    override val navUnit = "Unit"
    override val navBase = "Base"

    override val clear = "AC"
    override val backspace = "DEL"
    override val equals = "="
    override val history = "History"
    override val settings = "Settings"
    override val historyTitle = "Calculation History"
    override val historyEmpty = "No history yet"
    override val clearHistory = "Clear History"
    override val cancel = "Cancel"
    override val themeToggle = "Toggle Theme"
    override val languageToggle = "Toggle Language"
    override val error = "Error"
    override val computeError = "Calculation error"

    override val rad = "RAD"
    override val deg = "DEG"
    override val angleMode = "Angle Mode"

    override val tabTrig = "Trig"
    override val tabLog = "Log"
    override val tabHyper = "Hyper"
    override val tabOther = "More"

    override val funcSin = "sin"
    override val funcCos = "cos"
    override val funcTan = "tan"
    override val funcCot = "cot"
    override val funcSec = "sec"
    override val funcCsc = "csc"
    override val funcAsin = "asin"
    override val funcAcos = "acos"
    override val funcAtan = "atan"
    override val funcAcot = "acot"
    override val funcAsec = "asec"
    override val funcAcsc = "acsc"
    override val funcSinh = "sinh"
    override val funcCosh = "cosh"
    override val funcTanh = "tanh"
    override val funcCoth = "coth"
    override val funcSech = "sech"
    override val funcCsch = "csch"
    override val funcAsinh = "asinh"
    override val funcAcosh = "acosh"
    override val funcAtanh = "atanh"
    override val funcLn = "ln"
    override val funcLog = "log"
    override val funcLog2 = "log₂"
    override val funcLogBase = "logₐ"
    override val funcExp = "eˣ"
    override val funcSqrt = "√"
    override val funcNRoot = "ⁿ√"
    override val funcSquare = "x²"
    override val funcCube = "x³"
    override val funcRecip = "1/x"
    override val funcAbs = "|x|"
    override val funcFloor = "⌊x⌋"
    override val funcCeil = "⌈x⌉"
    override val funcFrac = "{}"
    override val funcMod = "mod"
    override val funcFact = "x!"
    override val funcSubfact = "!n"
    override val funcComb = "nCr"
    override val funcPerm = "nPr"
    override val funcGcd = "gcd"
    override val funcLcm = "lcm"
    override val funcPhi = "φ(n)"
    override val funcSum = "∑"
    override val funcProd = "∏"
    override val funcIntegral = "∫"
    override val funcLimit = "lim"
    override val funcDiff = "d/dx"
    override val funcPi = "π"
    override val funcE = "e"
    override val funcG = "g"
    override val funcAnd = "∧"
    override val funcOr = "∨"
    override val funcXor = "⊕"
    override val funcNot = "¬"

    override val percent = "%"

    override val unitTitle = "Unit Converter"
    override val category = "Category"
    override val selectCategory = "Select Category"
    override val inputValue = "Input Value"
    override val swap = "⇅ Swap"
    override val commonUnits = "Common Units"
    override val selectUnit = "Select Unit"
    override val result = "Result"

    override val baseTitle = "Base Converter"
    override val fromBase = "From Base"
    override val toBase = "To Base"
    override val inputNumber = "Input Number"
    override val baseComparison = "Base Comparison"
    override val bitOps = "Bit Operations"
    override val shiftLeft = "Shift Left 1"
    override val shiftRight = "Shift Right 1"
    override val customBase = "Custom Base"

    override val plotTitle = "Function Plot"
    override val plotEnterFunction = "Enter function f(x)"
    override val plotXmin = "X Min"
    override val plotXmax = "X Max"
    override val plotDraw = "Plot"
    override val plotReset = "Reset"
    override val plotClear = "Clear"
    override val plotCommon = "Common Functions"
    override val plotAddFunction = "Add Function"
    override val plotRemove = "Remove"
    override val plotIntersections = "Intersections"
    override val plotZoomIn = "Zoom In"
    override val plotZoomOut = "Zoom Out"
    override val plotNoData = "Enter a function and press Plot"
    override val plotError = "Plot error"

    override val equationTitle = "Equation Solver"
    override val eqLinearOne = "Linear (1 var)"
    override val eqQuadratic = "Quadratic"
    override val eqLinearTwo = "Linear (2 vars)"
    override val eqLinearThree = "Linear (3 vars)"
    override val eqNumeric = "Numeric"
    override val eqSolve = "Solve"
    override val eqSolution = "Solution"
    override val eqSteps = "Steps"
    override val eqFirstEquation = "First Equation"
    override val eqSecondEquation = "Second Equation"
    override val eqThirdEquation = "Third Equation"
    override val eqEquationForm = "Equation form"
    override val eqSystemForm = "System form"
    override val eqExpression = "Expression f(x)"
    override val eqInitialGuess = "Initial x₀"
    override val eqNoSolution = "No solution"
    override val eqUnknownType = "Unknown equation type"

    override fun categoryEn(id: String): String? = ZhStrings().categoryEn(id)
}

object I18n {
    val LocalStrings = staticCompositionLocalOf<AppStrings> { ZhStrings() }

    fun stringsFor(lang: Language): AppStrings = when (lang) {
        Language.ZH -> ZhStrings()
        Language.EN -> EnStrings()
    }
}
