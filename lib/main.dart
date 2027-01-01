import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/features/home/presentation/door_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wedding Invitation',
      home: const DoorScreen(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.plum,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.gold,
          brightness: Brightness.dark,
        ),
        splashFactory: InkSparkle.splashFactory,
      ),
    );
  }
}
