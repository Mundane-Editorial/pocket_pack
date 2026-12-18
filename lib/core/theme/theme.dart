import 'package:material_ui/material_ui.dart';

const forest = Color(0xff456c57),
    cream = Color(0xfff6f1e7),
    ink = Color(0xff293b34),
    sage = Color(0xffb8d8ba),
    peach = Color(0xffeaa66b);
final pocketTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: forest,
    primary: forest,
    surface: cream,
    onSurface: ink,
  ),
  scaffoldBackgroundColor: cream,
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(180, 56)),
  ),
);
