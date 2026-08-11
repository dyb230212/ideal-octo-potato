package com.supercalc.data

import kotlin.math.PI
import kotlin.math.pow

/**
 * 单位换算器
 * 支持100大类计量单位换算
 */
class UnitConverter {
    
    data class UnitCategory(
        val id: String,
        val nameKey: String,
        val units: List<UnitDef>
    )
    
    data class UnitDef(
        val id: String,
        val name: String,
        val factor: Double, // 相对于基准单位的换算系数
        val offset: Double = 0.0 // 偏移量（用于温度等）
    )
    
    // 全部100大类单位定义
    val categories: List<UnitCategory> = listOf(
        // ========== 一、时空几何类 ==========
        // 1. 时间
        UnitCategory("time", "cat_time", listOf(
            UnitDef("nanosecond", "纳秒 ns", 1e-9),
            UnitDef("microsecond", "微秒 μs", 1e-6),
            UnitDef("millisecond", "毫秒 ms", 1e-3),
            UnitDef("second", "秒 s", 1.0),
            UnitDef("minute", "分 min", 60.0),
            UnitDef("hour", "时 h", 3600.0),
            UnitDef("day", "天 d", 86400.0),
            UnitDef("week", "周", 604800.0),
            UnitDef("month", "月(30天)", 2592000.0),
            UnitDef("year", "年(365天)", 31536000.0),
        )),
        // 2. 长度
        UnitCategory("length", "cat_length", listOf(
            UnitDef("nanometer", "纳米 nm", 1e-9),
            UnitDef("micrometer", "微米 μm", 1e-6),
            UnitDef("millimeter", "毫米 mm", 1e-3),
            UnitDef("centimeter", "厘米 cm", 1e-2),
            UnitDef("decimeter", "分米 dm", 0.1),
            UnitDef("meter", "米 m", 1.0),
            UnitDef("kilometer", "千米 km", 1000.0),
            UnitDef("inch", "英寸 in", 0.0254),
            UnitDef("foot", "英尺 ft", 0.3048),
            UnitDef("yard", "码 yd", 0.9144),
            UnitDef("mile", "英里 mi", 1609.344),
            UnitDef("li", "里", 500.0),
            UnitDef("zhang", "丈", 3.333),
            UnitDef("chi", "尺", 0.333),
            UnitDef("cun", "寸", 0.0333),
        )),
        // 3. 面积
        UnitCategory("area", "cat_area", listOf(
            UnitDef("sq_mm", "平方毫米 mm²", 1e-6),
            UnitDef("sq_cm", "平方厘米 cm²", 1e-4),
            UnitDef("sq_dm", "平方分米 dm²", 0.01),
            UnitDef("sq_m", "平方米 m²", 1.0),
            UnitDef("sq_km", "平方千米 km²", 1e6),
            UnitDef("hectare", "公顷 ha", 10000.0),
            UnitDef("mu", "亩", 666.667),
            UnitDef("sq_inch", "平方英寸 in²", 0.00064516),
            UnitDef("sq_foot", "平方英尺 ft²", 0.092903),
            UnitDef("sq_yard", "平方码 yd²", 0.836127),
            UnitDef("acre", "英亩", 4046.86),
            UnitDef("sq_mile", "平方英里 mi²", 2589988.11),
        )),
        // 4. 体积
        UnitCategory("volume", "cat_volume", listOf(
            UnitDef("cu_mm", "立方毫米 mm³", 1e-9),
            UnitDef("cu_cm", "立方厘米 cm³", 1e-6),
            UnitDef("ml", "毫升 mL", 1e-6),
            UnitDef("liter", "升 L", 0.001),
            UnitDef("cu_dm", "立方分米 dm³", 0.001),
            UnitDef("cu_m", "立方米 m³", 1.0),
            UnitDef("cu_foot", "立方英尺 ft³", 0.0283168),
            UnitDef("cu_inch", "立方英寸 in³", 1.63871e-5),
            UnitDef("gallon_us", "美制加仑", 0.00378541),
            UnitDef("gallon_uk", "英制加仑", 0.00454609),
            UnitDef("fl_oz_us", "美制液盎司", 2.95735e-5),
            UnitDef("fl_oz_uk", "英制液盎司", 2.84131e-5),
            UnitDef("pint_us", "美制品脱", 0.000473176),
            UnitDef("quart_us", "美制夸脱", 0.000946353),
        )),
        // 5. 平面角
        UnitCategory("angle", "cat_angle", listOf(
            UnitDef("degree", "度 °", 1.0),
            UnitDef("arcminute", "角分 ′", 1.0/60),
            UnitDef("arcsecond", "角秒 ″", 1.0/3600),
            UnitDef("radian", "弧度 rad", 180.0/PI),
            UnitDef("gradian", "梯度 gon", 0.9),
            UnitDef("turn", "圈", 360.0),
        )),
        // 6. 立体角
        UnitCategory("solid_angle", "立体角", listOf(
            UnitDef("steradian", "球面度 sr", 1.0),
            UnitDef("square_degree", "平方度", (PI/180).pow(2)),
            UnitDef("spat", "球面", 4*PI),
        )),
        // 7. 角速度
        UnitCategory("angular_velocity", "角速度", listOf(
            UnitDef("rad_s", "弧度/秒 rad/s", 1.0),
            UnitDef("deg_s", "度/秒 °/s", PI/180),
            UnitDef("rpm", "转/分 rpm", 2*PI/60),
            UnitDef("rps", "转/秒 rps", 2*PI),
        )),
        // 8. 速度
        UnitCategory("speed", "cat_speed", listOf(
            UnitDef("m_s", "米/秒 m/s", 1.0),
            UnitDef("km_h", "千米/时 km/h", 1/3.6),
            UnitDef("mph", "英里/时 mph", 0.44704),
            UnitDef("knot", "节 kn", 0.514444),
            UnitDef("ft_s", "英尺/秒 ft/s", 0.3048),
            UnitDef("mach", "马赫(标准)", 340.29),
        )),
        // 9. 加速度
        UnitCategory("acceleration", "加速度", listOf(
            UnitDef("m_s2", "米/秒² m/s²", 1.0),
            UnitDef("g", "标准重力 g", 9.80665),
            UnitDef("ft_s2", "英尺/秒² ft/s²", 0.3048),
            UnitDef("gal", "伽 Gal", 0.01),
        )),
        // 10. 角加速度
        UnitCategory("angular_acceleration", "角加速度", listOf(
            UnitDef("rad_s2", "弧度/秒² rad/s²", 1.0),
            UnitDef("deg_s2", "度/秒² °/s²", PI/180),
            UnitDef("rpm_s", "转/分/秒 rpm/s", 2*PI/60),
        )),
        // 11. 曲率
        UnitCategory("curvature", "曲率", listOf(
            UnitDef("per_m", "每米 m⁻¹", 1.0),
            UnitDef("per_km", "每千米 km⁻¹", 0.001),
            UnitDef("diopter", "屈光度 D", 1.0),
        )),
        // 12. 视距
        UnitCategory("distance_astronomy", "天文距离", listOf(
            UnitDef("au", "天文单位 AU", 1.496e11),
            UnitDef("light_year", "光年 ly", 9.461e15),
            UnitDef("parsec", "秒差距 pc", 3.086e16),
            UnitDef("kpc", "千秒差距 kpc", 3.086e19),
            UnitDef("mpc", "兆秒差距 Mpc", 3.086e22),
        )),
        // 13. 弧长（与长度同维度，单列）
        UnitCategory("arc_length", "弧长", listOf(
            UnitDef("meter", "米 m", 1.0),
            UnitDef("kilometer", "千米 km", 1000.0),
            UnitDef("nautical_mile", "海里", 1852.0),
        )),
        // 14. 方位角（与平面角同维度）
        UnitCategory("azimuth", "方位角", listOf(
            UnitDef("degree", "度 °", 1.0),
            UnitDef("mil", "密位 mil", 0.05625),
            UnitDef("point", "方位点", 11.25),
        )),
        
        // ========== 二、力学质量力能类 ==========
        // 15. 质量
        UnitCategory("mass", "cat_mass", listOf(
            UnitDef("microgram", "微克 μg", 1e-9),
            UnitDef("milligram", "毫克 mg", 1e-6),
            UnitDef("gram", "克 g", 1e-3),
            UnitDef("kilogram", "千克 kg", 1.0),
            UnitDef("tonne", "吨 t", 1000.0),
            UnitDef("pound", "磅 lb", 0.453592),
            UnitDef("ounce", "盎司 oz", 0.0283495),
            UnitDef("jin", "斤", 0.5),
            UnitDef("liang", "两", 0.05),
            UnitDef("stone", "英石 st", 6.35029),
            UnitDef("ton_us", "美吨", 907.185),
            UnitDef("ton_uk", "英吨", 1016.05),
        )),
        // 16. 重量（力的一种，与力同量纲）
        UnitCategory("weight", "重量", listOf(
            UnitDef("newton", "牛顿 N", 1.0),
            UnitDef("kgf", "公斤力 kgf", 9.80665),
            UnitDef("lbf", "磅力 lbf", 4.44822),
            UnitDef("dyne", "达因 dyn", 1e-5),
        )),
        // 17. 力
        UnitCategory("force", "cat_force", listOf(
            UnitDef("newton", "牛顿 N", 1.0),
            UnitDef("kilonewton", "千牛 kN", 1000.0),
            UnitDef("kgf", "公斤力 kgf", 9.80665),
            UnitDef("lbf", "磅力 lbf", 4.44822),
            UnitDef("dyne", "达因 dyn", 1e-5),
            UnitDef("poundal", "磅达 pdl", 0.138255),
        )),
        // 18. 压强
        UnitCategory("pressure", "cat_pressure", listOf(
            UnitDef("pascal", "帕斯卡 Pa", 1.0),
            UnitDef("kilopascal", "千帕 kPa", 1000.0),
            UnitDef("megapascal", "兆帕 MPa", 1e6),
            UnitDef("bar", "巴 bar", 1e5),
            UnitDef("atm", "标准大气压 atm", 101325.0),
            UnitDef("mmhg", "毫米汞柱 mmHg", 133.322),
            UnitDef("cmh2o", "厘米水柱 cmH₂O", 98.0665),
            UnitDef("psi", "磅/平方英寸 psi", 6894.76),
            UnitDef("torr", "托 Torr", 133.322),
        )),
        // 19. 动量
        UnitCategory("momentum", "动量", listOf(
            UnitDef("kg_m_s", "千克·米/秒", 1.0),
            UnitDef("g_cm_s", "克·厘米/秒", 1e-5),
            UnitDef("lb_ft_s", "磅·英尺/秒", 0.138255),
        )),
        // 20. 冲量
        UnitCategory("impulse", "冲量", listOf(
            UnitDef("n_s", "牛·秒 N·s", 1.0),
            UnitDef("kg_m_s", "千克·米/秒", 1.0),
            UnitDef("lbf_s", "磅力·秒", 4.44822),
        )),
        // 21. 力矩
        UnitCategory("torque", "力矩", listOf(
            UnitDef("n_m", "牛·米 N·m", 1.0),
            UnitDef("kgf_m", "公斤力·米", 9.80665),
            UnitDef("lbf_ft", "磅力·英尺", 1.35582),
            UnitDef("lbf_in", "磅力·英寸", 0.112985),
            UnitDef("dyne_cm", "达因·厘米", 1e-7),
        )),
        // 22. 转动惯量
        UnitCategory("moment_of_inertia", "转动惯量", listOf(
            UnitDef("kg_m2", "千克·米²", 1.0),
            UnitDef("g_cm2", "克·厘米²", 1e-7),
            UnitDef("lb_ft2", "磅·英尺²", 0.0421401),
            UnitDef("lb_in2", "磅·英寸²", 0.00029264),
        )),
        // 23. 功
        UnitCategory("work", "功", listOf(
            UnitDef("joule", "焦耳 J", 1.0),
            UnitDef("kilojoule", "千焦 kJ", 1000.0),
            UnitDef("calorie", "卡路里 cal", 4.184),
            UnitDef("kcal", "千卡 kcal", 4184.0),
            UnitDef("kwh", "千瓦时 kWh", 3.6e6),
            UnitDef("ev", "电子伏特 eV", 1.602e-19),
            UnitDef("ft_lbf", "英尺·磅力", 1.35582),
        )),
        // 24. 能量
        UnitCategory("energy", "cat_energy", listOf(
            UnitDef("joule", "焦耳 J", 1.0),
            UnitDef("kilojoule", "千焦 kJ", 1000.0),
            UnitDef("megajoule", "兆焦 MJ", 1e6),
            UnitDef("calorie", "卡路里 cal", 4.184),
            UnitDef("kcal", "千卡 kcal", 4184.0),
            UnitDef("kwh", "千瓦时 kWh", 3.6e6),
            UnitDef("ev", "电子伏特 eV", 1.60218e-19),
            UnitDef("btu", "英热单位 BTU", 1055.06),
            UnitDef("ft_lbf", "英尺·磅", 1.35582),
        )),
        // 25. 功率
        UnitCategory("power", "cat_power", listOf(
            UnitDef("watt", "瓦 W", 1.0),
            UnitDef("kilowatt", "千瓦 kW", 1000.0),
            UnitDef("megawatt", "兆瓦 MW", 1e6),
            UnitDef("hp_metric", "公制马力", 735.499),
            UnitDef("hp_imperial", "英制马力 hp", 745.7),
            UnitDef("btu_h", "BTU/小时", 0.293071),
            UnitDef("ft_lbf_s", "英尺·磅/秒", 1.35582),
            UnitDef("cal_s", "卡/秒", 4.184),
        )),
        // 26. 密度
        UnitCategory("density", "密度", listOf(
            UnitDef("kg_m3", "千克/米³", 1.0),
            UnitDef("g_cm3", "克/厘米³", 1000.0),
            UnitDef("g_ml", "克/毫升", 1000.0),
            UnitDef("lb_ft3", "磅/英尺³", 16.0185),
            UnitDef("lb_in3", "磅/英寸³", 27679.9),
            UnitDef("tonne_m3", "吨/米³", 1000.0),
        )),
        // 27. 比重（相对密度，无量纲）
        UnitCategory("specific_gravity", "比重", listOf(
            UnitDef("sg", "比重(相对水)", 1.0),
        )),
        // 28. 黏度
        UnitCategory("viscosity", "黏度", listOf(
            UnitDef("pascal_second", "帕·秒 Pa·s", 1.0),
            UnitDef("poise", "泊 P", 0.1),
            UnitDef("centipoise", "厘泊 cP", 0.001),
            UnitDef("mPa_s", "毫帕·秒 mPa·s", 0.001),
            UnitDef("kgf_s_m2", "公斤力·秒/米²", 9.80665),
        )),
        // 29. 表面张力
        UnitCategory("surface_tension", "表面张力", listOf(
            UnitDef("n_m", "牛/米 N/m", 1.0),
            UnitDef("mN_m", "毫牛/米 mN/m", 0.001),
            UnitDef("dyn_cm", "达因/厘米 dyn/cm", 0.001),
            UnitDef("kgf_m", "公斤力/米", 9.80665),
        )),
        // 30. 弹性模量
        UnitCategory("elastic_modulus", "弹性模量", listOf(
            UnitDef("pascal", "帕斯卡 Pa", 1.0),
            UnitDef("gigapascal", "吉帕 GPa", 1e9),
            UnitDef("megapascal", "兆帕 MPa", 1e6),
            UnitDef("psi", "磅/平方英寸 psi", 6894.76),
            UnitDef("ksi", "千磅/平方英寸 ksi", 6.89476e6),
        )),
        // 31. 应力
        UnitCategory("stress", "应力", listOf(
            UnitDef("pascal", "帕斯卡 Pa", 1.0),
            UnitDef("megapascal", "兆帕 MPa", 1e6),
            UnitDef("n_mm2", "牛/毫米² N/mm²", 1e6),
            UnitDef("kgf_mm2", "公斤力/毫米²", 9.80665e6),
            UnitDef("psi", "磅/平方英寸 psi", 6894.76),
        )),
        // 32. 应变
        UnitCategory("strain", "应变", listOf(
            UnitDef("dimensionless", "无量纲", 1.0),
            UnitDef("percent", "百分比 %", 0.01),
            UnitDef("microstrain", "微应变 με", 1e-6),
        )),
        
        // ========== 三、热学类 ==========
        // 33. 热力学温度
        UnitCategory("temperature", "cat_temperature", listOf(
            UnitDef("kelvin", "开尔文 K", 1.0, 0.0),
            UnitDef("celsius", "摄氏度 °C", 1.0, 273.15),
            UnitDef("fahrenheit", "华氏度 °F", 5.0/9.0, 459.67*5/9),
            UnitDef("rankine", "兰金度 °R", 5.0/9.0, 0.0),
            UnitDef("reaumur", "列氏度 °Ré", 1.25, 273.15),
        )),
        // 34. 摄氏温度（与热力学温度同量纲，单列）
        UnitCategory("celsius_temp", "摄氏温度", listOf(
            UnitDef("celsius", "摄氏度 °C", 1.0, 0.0),
            UnitDef("fahrenheit", "华氏度 °F", 5.0/9.0, -32.0*5/9),
            UnitDef("kelvin", "开尔文 K", 1.0, -273.15),
        )),
        // 35. 热量
        UnitCategory("heat", "热量", listOf(
            UnitDef("joule", "焦耳 J", 1.0),
            UnitDef("calorie", "卡路里 cal", 4.184),
            UnitDef("kcal", "千卡 kcal", 4184.0),
            UnitDef("btu", "英热单位 BTU", 1055.06),
            UnitDef("therm", "撒姆 therm", 1.055e8),
        )),
        // 36. 热容
        UnitCategory("heat_capacity", "热容", listOf(
            UnitDef("j_k", "焦/开 J/K", 1.0),
            UnitDef("kj_k", "千焦/开 kJ/K", 1000.0),
            UnitDef("cal_c", "卡/摄氏度 cal/°C", 4.184),
            UnitDef("btu_f", "BTU/°F", 1899.11),
        )),
        // 37. 比热容
        UnitCategory("specific_heat", "比热容", listOf(
            UnitDef("j_kg_k", "焦/(千克·开)", 1.0),
            UnitDef("kj_kg_k", "千焦/(千克·开)", 1000.0),
            UnitDef("cal_g_c", "卡/(克·°C)", 4184.0),
            UnitDef("btu_lb_f", "BTU/(磅·°F)", 4186.8),
        )),
        // 38. 热导率
        UnitCategory("thermal_conductivity", "热导率", listOf(
            UnitDef("w_m_k", "瓦/(米·开)", 1.0),
            UnitDef("cal_cm_s_c", "卡/(厘米·秒·°C)", 418.4),
            UnitDef("btu_ft_h_f", "BTU/(英尺·时·°F)", 1.73073),
            UnitDef("w_cm_c", "瓦/(厘米·°C)", 100.0),
        )),
        // 39. 热膨胀系数
        UnitCategory("thermal_expansion", "热膨胀系数", listOf(
            UnitDef("per_k", "每开 K⁻¹", 1.0),
            UnitDef("per_c", "每摄氏度 °C⁻¹", 1.0),
            UnitDef("per_f", "每华氏度 °F⁻¹", 5.0/9.0),
            UnitDef("ppm_c", "ppm/°C", 1e-6),
        )),
        // 40. 焓
        UnitCategory("enthalpy", "焓", listOf(
            UnitDef("j_kg", "焦/千克 J/kg", 1.0),
            UnitDef("kj_kg", "千焦/千克 kJ/kg", 1000.0),
            UnitDef("cal_g", "卡/克 cal/g", 4184.0),
            UnitDef("btu_lb", "BTU/磅", 2326.0),
        )),
        // 41. 熵
        UnitCategory("entropy", "熵", listOf(
            UnitDef("j_k", "焦/开 J/K", 1.0),
            UnitDef("kj_k", "千焦/开 kJ/K", 1000.0),
            UnitDef("cal_k", "卡/开 cal/K", 4.184),
            UnitDef("j_kg_k", "焦/(千克·开)", 1.0),
            UnitDef("kj_kg_k", "千焦/(千克·开)", 1000.0),
        )),
        
        // ========== 四、电磁学类 ==========
        // 42. 电流
        UnitCategory("current", "cat_current", listOf(
            UnitDef("ampere", "安 A", 1.0),
            UnitDef("milliamp", "毫安 mA", 1e-3),
            UnitDef("microamp", "微安 μA", 1e-6),
            UnitDef("kiloamp", "千安 kA", 1000.0),
            UnitDef("nanoamp", "纳安 nA", 1e-9),
        )),
        // 43. 电压
        UnitCategory("voltage", "cat_voltage", listOf(
            UnitDef("volt", "伏 V", 1.0),
            UnitDef("millivolt", "毫伏 mV", 1e-3),
            UnitDef("kilovolt", "千伏 kV", 1000.0),
            UnitDef("megavolt", "兆伏 MV", 1e6),
            UnitDef("microvolt", "微伏 μV", 1e-6),
        )),
        // 44. 电荷量
        UnitCategory("charge", "电荷量", listOf(
            UnitDef("coulomb", "库仑 C", 1.0),
            UnitDef("millicoulomb", "毫库 mC", 1e-3),
            UnitDef("microcoulomb", "微库 μC", 1e-6),
            UnitDef("nanocoulomb", "纳库 nC", 1e-9),
            UnitDef("ampere_hour", "安时 Ah", 3600.0),
            UnitDef("milliamp_hour", "毫安时 mAh", 3.6),
            UnitDef("faraday", "法拉第 F", 96485.0),
            UnitDef("elementary_charge", "元电荷 e", 1.602e-19),
        )),
        // 45. 电阻
        UnitCategory("resistance", "cat_resistance", listOf(
            UnitDef("ohm", "欧 Ω", 1.0),
            UnitDef("kiloohm", "千欧 kΩ", 1000.0),
            UnitDef("megaohm", "兆欧 MΩ", 1e6),
            UnitDef("milliohm", "毫欧 mΩ", 1e-3),
            UnitDef("microohm", "微欧 μΩ", 1e-6),
        )),
        // 46. 电导
        UnitCategory("conductance", "电导", listOf(
            UnitDef("siemens", "西门子 S", 1.0),
            UnitDef("millisiemens", "毫西门子 mS", 1e-3),
            UnitDef("microsiemens", "微西门子 μS", 1e-6),
            UnitDef("kilosiemens", "千西门子 kS", 1000.0),
        )),
        // 47. 电容
        UnitCategory("capacitance", "电容", listOf(
            UnitDef("farad", "法 F", 1.0),
            UnitDef("millifarad", "毫法 mF", 1e-3),
            UnitDef("microfarad", "微法 μF", 1e-6),
            UnitDef("nanofarad", "纳法 nF", 1e-9),
            UnitDef("picofarad", "皮法 pF", 1e-12),
            UnitDef("kilofarad", "千法 kF", 1000.0),
        )),
        // 48. 电感
        UnitCategory("inductance", "电感", listOf(
            UnitDef("henry", "亨 H", 1.0),
            UnitDef("millihenry", "毫亨 mH", 1e-3),
            UnitDef("microhenry", "微亨 μH", 1e-6),
            UnitDef("nanohenry", "纳亨 nH", 1e-9),
            UnitDef("kilohenry", "千亨 kH", 1000.0),
        )),
        // 49. 电场强度
        UnitCategory("electric_field", "电场强度", listOf(
            UnitDef("v_m", "伏/米 V/m", 1.0),
            UnitDef("v_cm", "伏/厘米 V/cm", 100.0),
            UnitDef("kv_m", "千伏/米 kV/m", 1000.0),
            UnitDef("kv_cm", "千伏/厘米 kV/cm", 100000.0),
            UnitDef("n_c", "牛/库 N/C", 1.0),
        )),
        // 50. 电位移通量
        UnitCategory("electric_flux", "电通量", listOf(
            UnitDef("v_m", "伏·米 V·m", 1.0),
            UnitDef("n_m2_c", "牛·米²/库", 1.0),
        )),
        // 51. 磁感应强度
        UnitCategory("magnetic_flux_density", "磁感应强度", listOf(
            UnitDef("tesla", "特斯拉 T", 1.0),
            UnitDef("gauss", "高斯 Gs", 1e-4),
            UnitDef("millitesla", "毫特 mT", 1e-3),
            UnitDef("microtesla", "微特 μT", 1e-6),
            UnitDef("nanotesla", "纳特 nT", 1e-9),
        )),
        // 52. 磁通量
        UnitCategory("magnetic_flux", "磁通量", listOf(
            UnitDef("weber", "韦伯 Wb", 1.0),
            UnitDef("milliweber", "毫韦 mWb", 1e-3),
            UnitDef("microweber", "微韦 μWb", 1e-6),
            UnitDef("maxwell", "麦克斯韦 Mx", 1e-8),
        )),
        // 53. 磁场强度
        UnitCategory("magnetic_field_strength", "磁场强度", listOf(
            UnitDef("a_m", "安/米 A/m", 1.0),
            UnitDef("oersted", "奥斯特 Oe", 79.5775),
            UnitDef("a_cm", "安/厘米 A/cm", 100.0),
            UnitDef("ka_m", "千安/米 kA/m", 1000.0),
        )),
        // 54. 电阻率
        UnitCategory("resistivity", "电阻率", listOf(
            UnitDef("ohm_m", "欧·米 Ω·m", 1.0),
            UnitDef("ohm_cm", "欧·厘米 Ω·cm", 0.01),
            UnitDef("ohm_mm2_m", "欧·毫米²/米", 1e-6),
            UnitDef("microohm_m", "微欧·米 μΩ·m", 1e-6),
        )),
        // 55. 介电常数
        UnitCategory("permittivity", "介电常数", listOf(
            UnitDef("f_m", "法/米 F/m", 1.0),
            UnitDef("pf_m", "皮法/米 pF/m", 1e-12),
            UnitDef("relative", "相对介电常数 εr", 8.854e-12),
        )),
        // 56. 磁导率
        UnitCategory("permeability", "磁导率", listOf(
            UnitDef("h_m", "亨/米 H/m", 1.0),
            UnitDef("nh_m", "纳亨/米 nH/m", 1e-9),
            UnitDef("relative", "相对磁导率 μr", 4*PI*1e-7),
        )),
        // 57. 电功率
        UnitCategory("electric_power", "电功率", listOf(
            UnitDef("watt", "瓦 W", 1.0),
            UnitDef("kilowatt", "千瓦 kW", 1000.0),
            UnitDef("megawatt", "兆瓦 MW", 1e6),
            UnitDef("gigawatt", "吉瓦 GW", 1e9),
            UnitDef("milliwatt", "毫瓦 mW", 1e-3),
            UnitDef("horsepower", "马力 hp", 745.7),
            UnitDef("va", "伏安 VA", 1.0),
            UnitDef("kva", "千伏安 kVA", 1000.0),
        )),
        // 58. 电磁辐射强度
        UnitCategory("radiation_intensity", "电磁辐射强度", listOf(
            UnitDef("w_m2", "瓦/米² W/m²", 1.0),
            UnitDef("mw_cm2", "毫瓦/厘米² mW/cm²", 10.0),
            UnitDef("w_cm2", "瓦/厘米² W/cm²", 10000.0),
            UnitDef("kw_m2", "千瓦/米² kW/m²", 1000.0),
        )),
        
        // ========== 五、光学类 ==========
        // 59. 发光强度
        UnitCategory("luminous_intensity", "发光强度", listOf(
            UnitDef("candela", "坎德拉 cd", 1.0),
            UnitDef("candlepower", "烛光 cp", 1.0),
            UnitDef("hefner", "赫夫纳灯", 0.9),
        )),
        // 60. 光通量
        UnitCategory("luminous_flux", "光通量", listOf(
            UnitDef("lumen", "流明 lm", 1.0),
            UnitDef("candela_steradian", "坎·球面度 cd·sr", 1.0),
        )),
        // 61. 光照度
        UnitCategory("illuminance", "光照度", listOf(
            UnitDef("lux", "勒克斯 lx", 1.0),
            UnitDef("phot", "辐透 ph", 10000.0),
            UnitDef("footcandle", "英尺烛光 fc", 10.7639),
            UnitDef("lumen_sq_m", "流明/米² lm/m²", 1.0),
            UnitDef("lumen_sq_cm", "流明/厘米² lm/cm²", 10000.0),
        )),
        // 62. 光亮度
        UnitCategory("luminance", "cat_luminance", listOf(
            UnitDef("candela_m2", "坎/米² cd/m²", 1.0),
            UnitDef("nit", "尼特 nt", 1.0),
            UnitDef("stilb", "熙提 sb", 10000.0),
            UnitDef("lambert", "朗伯 L", 3183.1),
            UnitDef("footlambert", "英尺朗伯 fL", 3.42626),
            UnitDef("candela_cm2", "坎/厘米² cd/cm²", 10000.0),
        )),
        // 63. 曝光量
        UnitCategory("exposure", "曝光量", listOf(
            UnitDef("lux_second", "勒·秒 lx·s", 1.0),
            UnitDef("lux_hour", "勒·时 lx·h", 3600.0),
            UnitDef("phot_second", "辐透·秒 ph·s", 10000.0),
        )),
        // 64. 折射率
        UnitCategory("refractive_index", "折射率", listOf(
            UnitDef("dimensionless", "无量纲", 1.0),
        )),
        // 65. 波长
        UnitCategory("wavelength", "波长", listOf(
            UnitDef("nanometer", "纳米 nm", 1e-9),
            UnitDef("micrometer", "微米 μm", 1e-6),
            UnitDef("angstrom", "埃 Å", 1e-10),
            UnitDef("millimeter", "毫米 mm", 1e-3),
        )),
        // 66. 透光率
        UnitCategory("transmittance", "透光率", listOf(
            UnitDef("percent", "百分比 %", 0.01),
            UnitDef("decimal", "小数", 1.0),
        )),
        
        // ========== 六、波动声学类 ==========
        // 67. 频率
        UnitCategory("frequency", "cat_frequency", listOf(
            UnitDef("hertz", "赫兹 Hz", 1.0),
            UnitDef("kilohertz", "千赫 kHz", 1000.0),
            UnitDef("megahertz", "兆赫 MHz", 1e6),
            UnitDef("gigahertz", "吉赫 GHz", 1e9),
            UnitDef("terahertz", "太赫 THz", 1e12),
            UnitDef("rpm", "转/分 rpm", 1/60.0),
            UnitDef("rps", "转/秒 rps", 1.0),
        )),
        // 68. 周期
        UnitCategory("period", "周期", listOf(
            UnitDef("second", "秒 s", 1.0),
            UnitDef("millisecond", "毫秒 ms", 1e-3),
            UnitDef("microsecond", "微秒 μs", 1e-6),
            UnitDef("nanosecond", "纳秒 ns", 1e-9),
            UnitDef("minute", "分 min", 60.0),
        )),
        // 69. 声压
        UnitCategory("sound_pressure", "声压", listOf(
            UnitDef("pascal", "帕斯卡 Pa", 1.0),
            UnitDef("microbar", "微巴 μbar", 0.1),
            UnitDef("dyne_cm2", "达因/厘米²", 0.1),
            UnitDef("db_spl", "分贝(dB SPL)", 2e-5), // 参考值
        )),
        // 70. 声强
        UnitCategory("sound_intensity", "声强", listOf(
            UnitDef("w_m2", "瓦/米² W/m²", 1.0),
            UnitDef("mw_cm2", "毫瓦/厘米² mW/cm²", 10.0),
            UnitDef("w_cm2", "瓦/厘米² W/cm²", 10000.0),
        )),
        // 71. 声级
        UnitCategory("sound_level", "声级", listOf(
            UnitDef("decibel", "分贝 dB", 1.0),
            UnitDef("neper", "奈培 Np", 8.686),
            UnitDef("bel", "贝尔 B", 10.0),
        )),
        // 72. 阻尼系数
        UnitCategory("damping", "阻尼系数", listOf(
            UnitDef("per_second", "每秒 s⁻¹", 1.0),
            UnitDef("hz", "赫兹 Hz", 1.0),
            UnitDef("damping_ratio", "阻尼比(无量纲)", 1.0),
        )),
        // 73. 波速
        UnitCategory("wave_speed", "波速", listOf(
            UnitDef("m_s", "米/秒 m/s", 1.0),
            UnitDef("km_h", "千米/时 km/h", 1/3.6),
            UnitDef("ft_s", "英尺/秒 ft/s", 0.3048),
            UnitDef("mph", "英里/时 mph", 0.44704),
        )),
        
        // ========== 七、化学物质计量类 ==========
        // 74. 物质的量
        UnitCategory("amount_of_substance", "物质的量", listOf(
            UnitDef("mole", "摩尔 mol", 1.0),
            UnitDef("millimole", "毫摩尔 mmol", 1e-3),
            UnitDef("micromole", "微摩尔 μmol", 1e-6),
            UnitDef("kilomole", "千摩尔 kmol", 1000.0),
            UnitDef("equivalent", "当量 eq", 1.0),
        )),
        // 75. 摩尔浓度
        UnitCategory("molar_concentration", "摩尔浓度", listOf(
            UnitDef("mol_l", "摩尔/升 mol/L", 1.0),
            UnitDef("mmol_l", "毫摩尔/升 mmol/L", 1e-3),
            UnitDef("mol_m3", "摩尔/米³", 1e-3),
            UnitDef("kmol_m3", "千摩尔/米³", 1.0),
        )),
        // 76. 质量浓度
        UnitCategory("mass_concentration", "质量浓度", listOf(
            UnitDef("kg_m3", "千克/米³", 1.0),
            UnitDef("g_l", "克/升 g/L", 1.0),
            UnitDef("mg_l", "毫克/升 mg/L", 1e-3),
            UnitDef("μg_ml", "微克/毫升 μg/mL", 1e-3),
            UnitDef("g_cm3", "克/厘米³", 1000.0),
        )),
        // 77. 质量分数
        UnitCategory("mass_fraction", "质量分数", listOf(
            UnitDef("decimal", "小数", 1.0),
            UnitDef("percent", "百分比 %", 0.01),
            UnitDef("ppm", "ppm", 1e-6),
            UnitDef("ppb", "ppb", 1e-9),
            UnitDef("ppt", "ppt", 1e-12),
        )),
        // 78. 体积分数
        UnitCategory("volume_fraction", "体积分数", listOf(
            UnitDef("decimal", "小数", 1.0),
            UnitDef("percent", "百分比 %", 0.01),
            UnitDef("ppm", "ppm", 1e-6),
            UnitDef("ppb", "ppb", 1e-9),
        )),
        // 79. 溶解度
        UnitCategory("solubility", "溶解度", listOf(
            UnitDef("g_100g", "克/100克溶剂", 0.01),
            UnitDef("mol_l", "摩尔/升 mol/L", 1.0),
            UnitDef("g_l", "克/升 g/L", 1.0),
            UnitDef("mg_ml", "毫克/毫升 mg/mL", 1.0),
        )),
        // 80. 酸碱度pH
        UnitCategory("ph", "酸碱度pH", listOf(
            UnitDef("ph", "pH值", 1.0),
        )),
        // 81. 反应速率
        UnitCategory("reaction_rate", "反应速率", listOf(
            UnitDef("mol_l_s", "摩尔/(升·秒)", 1.0),
            UnitDef("mol_l_min", "摩尔/(升·分)", 1/60.0),
            UnitDef("mol_m3_s", "摩尔/(米³·秒)", 1e-3),
        )),
        // 82. 当量浓度
        UnitCategory("normality", "当量浓度", listOf(
            UnitDef("eq_l", "当量/升 N", 1.0),
            UnitDef("meq_l", "毫当量/升 mN", 1e-3),
        )),
        // 83. 扩散系数
        UnitCategory("diffusion", "扩散系数", listOf(
            UnitDef("m2_s", "米²/秒 m²/s", 1.0),
            UnitDef("cm2_s", "厘米²/秒 cm²/s", 1e-4),
            UnitDef("mm2_s", "毫米²/秒 mm²/s", 1e-6),
            UnitDef("m2_h", "米²/时 m²/h", 1/3600.0),
        )),
        
        // ========== 八、天文地理类 ==========
        // 84. 大气压强（与压强同量纲）
        UnitCategory("atmospheric_pressure", "大气压强", listOf(
            UnitDef("pascal", "帕斯卡 Pa", 1.0),
            UnitDef("hectopascal", "百帕 hPa", 100.0),
            UnitDef("kilopascal", "千帕 kPa", 1000.0),
            UnitDef("bar", "巴 bar", 1e5),
            UnitDef("atm", "标准大气压 atm", 101325.0),
            UnitDef("mmhg", "毫米汞柱 mmHg", 133.322),
            UnitDef("inhg", "英寸汞柱 inHg", 3386.39),
            UnitDef("psi", "磅/平方英寸 psi", 6894.76),
        )),
        // 85. 降雨量
        UnitCategory("rainfall", "降雨量", listOf(
            UnitDef("millimeter", "毫米 mm", 1.0),
            UnitDef("centimeter", "厘米 cm", 10.0),
            UnitDef("inch", "英寸 in", 25.4),
            UnitDef("liter_m2", "升/米² L/m²", 1.0),
        )),
        // 86. 风速（与速度同量纲）
        UnitCategory("wind_speed", "风速", listOf(
            UnitDef("m_s", "米/秒 m/s", 1.0),
            UnitDef("km_h", "千米/时 km/h", 1/3.6),
            UnitDef("mph", "英里/时 mph", 0.44704),
            UnitDef("knot", "节 kn", 0.514444),
            UnitDef("ft_s", "英尺/秒 ft/s", 0.3048),
            UnitDef("beaufort", "蒲福风级", 0.836), // 近似
        )),
        // 87. 潮位
        UnitCategory("tide_level", "潮位", listOf(
            UnitDef("meter", "米 m", 1.0),
            UnitDef("centimeter", "厘米 cm", 0.01),
            UnitDef("foot", "英尺 ft", 0.3048),
        )),
        // 88. 星等
        UnitCategory("magnitude", "星等", listOf(
            UnitDef("magnitude", "星等(对数)", 1.0),
        )),
        // 89. 日照时长
        UnitCategory("sunshine_duration", "日照时长", listOf(
            UnitDef("hour", "小时 h", 1.0),
            UnitDef("minute", "分 min", 1/60.0),
            UnitDef("second", "秒 s", 1/3600.0),
            UnitDef("day", "天 d", 24.0),
        )),
        // 90. 海拔高度
        UnitCategory("altitude", "海拔高度", listOf(
            UnitDef("meter", "米 m", 1.0),
            UnitDef("kilometer", "千米 km", 1000.0),
            UnitDef("foot", "英尺 ft", 0.3048),
            UnitDef("mile", "英里 mi", 1609.344),
        )),
        
        // ========== 九、生活工程统计类 ==========
        // 91. 流量
        UnitCategory("flow_rate", "流量", listOf(
            UnitDef("m3_s", "米³/秒 m³/s", 1.0),
            UnitDef("m3_h", "米³/时 m³/h", 1/3600.0),
            UnitDef("l_s", "升/秒 L/s", 0.001),
            UnitDef("l_min", "升/分 L/min", 1/60000.0),
            UnitDef("l_h", "升/时 L/h", 1/3.6e6),
            UnitDef("gal_min_us", "美制加仑/分 gpm", 6.309e-5),
            UnitDef("ft3_s", "英尺³/秒 ft³/s", 0.0283168),
            UnitDef("ft3_min", "英尺³/分 CFM", 4.719e-4),
        )),
        // 92. 转速
        UnitCategory("rotational_speed", "转速", listOf(
            UnitDef("rpm", "转/分 rpm", 1.0),
            UnitDef("rps", "转/秒 rps", 60.0),
            UnitDef("rad_s", "弧度/秒 rad/s", 60/(2*PI)),
            UnitDef("deg_s", "度/秒 °/s", 1/6.0),
        )),
        // 93. 载重
        UnitCategory("load_capacity", "载重", listOf(
            UnitDef("kilogram", "千克 kg", 1.0),
            UnitDef("tonne", "吨 t", 1000.0),
            UnitDef("pound", "磅 lb", 0.453592),
            UnitDef("newton", "牛 N", 1/9.80665),
        )),
        // 94. 容积率
        UnitCategory("floor_area_ratio", "容积率", listOf(
            UnitDef("decimal", "小数", 1.0),
            UnitDef("percent", "百分比 %", 0.01),
        )),
        // 95. 耗电量
        UnitCategory("electricity_consumption", "耗电量", listOf(
            UnitDef("kwh", "千瓦时 kWh", 1.0),
            UnitDef("wh", "瓦时 Wh", 0.001),
            UnitDef("mwh", "兆瓦时 MWh", 1000.0),
            UnitDef("joule", "焦耳 J", 1/3.6e6),
            UnitDef("degree", "度", 1.0),
        )),
        // 96. 油耗
        UnitCategory("fuel_consumption", "油耗", listOf(
            UnitDef("l_100km", "升/100公里 L/100km", 1.0),
            UnitDef("km_l", "公里/升 km/L", 100.0),
            UnitDef("mpg_us", "英里/美制加仑 mpg", 235.215),
            UnitDef("mpg_uk", "英里/英制加仑 mpg(UK)", 282.481),
            UnitDef("ml_km", "毫升/公里 mL/km", 0.1),
        )),
        // 97. 含水率
        UnitCategory("moisture_content", "含水率", listOf(
            UnitDef("percent", "百分比 %", 0.01),
            UnitDef("decimal", "小数", 1.0),
            UnitDef("ppm", "ppm", 1e-6),
            UnitDef("g_kg", "克/千克 g/kg", 0.001),
        )),
        // 98. 折旧率
        UnitCategory("depreciation_rate", "折旧率", listOf(
            UnitDef("percent_year", "%/年", 0.01),
            UnitDef("decimal_year", "小数/年", 1.0),
            UnitDef("percent_month", "%/月", 0.12),
        )),
        // 99. 心率
        UnitCategory("heart_rate", "心率", listOf(
            UnitDef("bpm", "次/分 bpm", 1.0),
            UnitDef("bps", "次/秒 bps", 60.0),
            UnitDef("per_minute", "次/分钟", 1.0),
        )),
        // 100. 像素密度
        UnitCategory("pixel_density", "像素密度", listOf(
            UnitDef("ppi", "像素/英寸 PPI", 1.0),
            UnitDef("ppc", "像素/厘米 PPC", 2.54),
            UnitDef("dpcm", "点/厘米 dpcm", 2.54),
            UnitDef("dpx", "像素/毫米 px/mm", 25.4),
        )),
    )
    
    /**
     * 单位换算
     */
    fun convert(categoryId: String, value: Double, fromUnitId: String, toUnitId: String): Double {
        val category = categories.find { it.id == categoryId }
            ?: throw IllegalArgumentException("Unknown category: $categoryId")
        
        val fromUnit = category.units.find { it.id == fromUnitId }
            ?: throw IllegalArgumentException("Unknown unit: $fromUnitId")
        val toUnit = category.units.find { it.id == toUnitId }
            ?: throw IllegalArgumentException("Unknown unit: $toUnitId")
        
        // 特殊处理温度类别（有偏移量）
        if (categoryId == "temperature" || categoryId == "celsius_temp") {
            // 先转换到基准单位（开尔文 / 摄氏度）
            val baseValue = (value * fromUnit.factor) + fromUnit.offset
            // 再转换到目标单位
            return (baseValue - toUnit.offset) / toUnit.factor
        }
        
        // 普通线性换算
        return value * fromUnit.factor / toUnit.factor
    }
    
    /**
     * 获取类别列表
     */
    val categoryList: List<UnitCategory> get() = categories
    
    /**
     * 根据ID获取类别
     */
    fun getCategoryById(id: String): UnitCategory? = categories.find { it.id == id }
}
