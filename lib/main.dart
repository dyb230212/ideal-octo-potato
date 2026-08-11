import 'package:flutter/material.dart';

import 'app.dart';
import 'services/app_settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettingsService.instance.load();
  runApp(const LightReaderApp());
}
