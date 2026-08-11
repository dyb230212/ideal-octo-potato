package com.supercalc.util

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

// DataStore 实例
private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "calc_preferences")

/**
 * 偏好设置管理器
 * 管理主题、语言、角度模式等用户偏好
 */
class PreferencesManager(private val context: Context) {
    
    companion object {
        // 键定义
        private val KEY_DARK_MODE = booleanPreferencesKey("dark_mode")
        private val KEY_LANGUAGE = stringPreferencesKey("language")
        private val KEY_ANGLE_MODE = stringPreferencesKey("angle_mode")
        private val KEY_DECIMAL_PLACES = intPreferencesKey("decimal_places")
        private val KEY_RESULT_FORMAT = stringPreferencesKey("result_format")
        private val KEY_HISTORY = stringPreferencesKey("history")
    }
    
    // 深色模式
    val darkMode: Flow<Boolean> = context.dataStore.data.map { preferences ->
        preferences[KEY_DARK_MODE] ?: false
    }
    
    suspend fun setDarkMode(enabled: Boolean) {
        context.dataStore.edit { preferences ->
            preferences[KEY_DARK_MODE] = enabled
        }
    }
    
    // 语言
    val language: Flow<String> = context.dataStore.data.map { preferences ->
        preferences[KEY_LANGUAGE] ?: "system"
    }
    
    suspend fun setLanguage(lang: String) {
        context.dataStore.edit { preferences ->
            preferences[KEY_LANGUAGE] = lang
        }
    }
    
    // 角度模式
    val angleMode: Flow<String> = context.dataStore.data.map { preferences ->
        preferences[KEY_ANGLE_MODE] ?: "radian"
    }
    
    suspend fun setAngleMode(mode: String) {
        context.dataStore.edit { preferences ->
            preferences[KEY_ANGLE_MODE] = mode
        }
    }
    
    // 小数位数
    val decimalPlaces: Flow<Int> = context.dataStore.data.map { preferences ->
        preferences[KEY_DECIMAL_PLACES] ?: 6
    }
    
    suspend fun setDecimalPlaces(places: Int) {
        context.dataStore.edit { preferences ->
            preferences[KEY_DECIMAL_PLACES] = places
        }
    }
    
    // 结果格式
    val resultFormat: Flow<String> = context.dataStore.data.map { preferences ->
        preferences[KEY_RESULT_FORMAT] ?: "decimal"
    }
    
    suspend fun setResultFormat(format: String) {
        context.dataStore.edit { preferences ->
            preferences[KEY_RESULT_FORMAT] = format
        }
    }
    
    // 计算历史（\u0001 分隔持久化）
    val history: Flow<List<String>> = context.dataStore.data.map { preferences ->
        val raw = preferences[KEY_HISTORY] ?: ""
        if (raw.isEmpty()) emptyList() else raw.split("\u0001")
    }
    
    suspend fun saveHistory(items: List<String>) {
        context.dataStore.edit { preferences ->
            preferences[KEY_HISTORY] = items.joinToString("\u0001")
        }
    }
}
