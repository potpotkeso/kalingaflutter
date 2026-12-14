import 'package:material_ui/material_ui.dart';
import 'app_design_system.dart';

export 'app_design_system.dart' show AppColors;

ThemeData buildTheme() {
  return AdminDesignTokens.apply(ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.amber,
      brightness: Brightness.light,
      primary: AppColors.amber,
      secondary: AppColors.teal,
      surface: AppColors.white,
    ),
  ));
}
