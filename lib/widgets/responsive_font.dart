import 'package:material_ui/material_ui.dart';

double responsiveFontSize(BuildContext context, double baseSize) {
  final width = MediaQuery.sizeOf(context).width;
  final scale = (width / 800).clamp(0.5, 2.0);
  return baseSize * scale;
}
