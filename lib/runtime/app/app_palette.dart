part of 'package:unispace/app/unispace_runtime.dart';

class AppPalette {
  AppPalette._();

  static const Color bg = Color(0xFF0A0D14);
  static const Color surface = Color(0xFF111520);
  static const Color surface2 = Color(0xFF161C2E);
  static const Color accent = Color(0xFF4F8EFF);
  static const Color accent2 = Color(0xFF7C5CFC);
  static const Color accent3 = Color(0xFF00D4AA);
  static const Color text = Color(0xFFEEF0F7);
  static const Color text2 = Color(0xFF8892B0);
  static const Color text3 = Color(0xFF4A5568);
  static const Color danger = Color(0xFFFF4F6A);
  static const Color warn = Color(0xFFF6A623);
  static const Color border = Color(0x12FFFFFF);

  static const LinearGradient mainGradient = LinearGradient(
    colors: [accent, accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
