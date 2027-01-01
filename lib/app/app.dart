import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/main.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
  runApp(const MyApp());
}
