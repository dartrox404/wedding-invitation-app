import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/preferences_service.dart';
import 'package:wedding_app/main.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferencesService.instance.init();
  await AudioService.instance.init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
  runApp(const MyApp());
}
