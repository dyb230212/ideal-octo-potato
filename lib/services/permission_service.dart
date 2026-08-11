import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// 请求扫描本地存储所需权限，返回是否已授权。
  /// 适配新版安卓：Android 11+ 使用 MANAGE_EXTERNAL_STORAGE，
  /// Android 10- 使用 READ_EXTERNAL_STORAGE。
  static Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;
    if (kIsWeb) return true;

    if (await Permission.manageExternalStorage.isGranted) return true;

    if (Platform.isAndroid) {
      final version = int.tryParse(Platform.version.split(' ').first) ?? 0;
      if (version >= 30) {
        final status = await Permission.manageExternalStorage.request();
        if (status.isGranted) return true;
        if (status.isPermanentlyDenied || status.isDenied) {
          await openAppSettings();
        }
        return await Permission.manageExternalStorage.isGranted;
      }
    }

    final status = await Permission.storage.request();
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return status.isGranted;
  }

  static Future<bool> hasStoragePermission() async {
    if (!Platform.isAndroid || kIsWeb) return true;
    if (await Permission.manageExternalStorage.isGranted) return true;
    if (Platform.isAndroid) {
      final version = int.tryParse(Platform.version.split(' ').first) ?? 0;
      if (version >= 30) {
        return await Permission.manageExternalStorage.isGranted;
      }
    }
    return await Permission.storage.isGranted;
  }
}
