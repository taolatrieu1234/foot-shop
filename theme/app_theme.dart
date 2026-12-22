import 'package:flutter/material.dart';

/// Danh sách 7 trang chính của ứng dụng FOOTSHOP / ROOST.
///
/// Đã loại bỏ hoàn toàn trang `WALK` theo đúng `hệ thống.md`.
enum FootshopPage {
  pick('PICK', 'Featured showcase'),
  look('LOOK', '2D shoe layers'),
  line('LINE', 'Horizontal collection'),
  ball('BALL', 'Catalog & filters'),
  portraits('PORTRAITS', 'Bird inspirations'),
  stories('STORIES', 'Kept in a shoebox'),
  roost('ROOST', 'Newsletter & hub');

  const FootshopPage(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

/// Bảng màu, kiểu chữ và tiện ích giao diện dùng chung cho toàn bộ `lib/footshop/`.
class AppTheme {
  AppTheme._();

  // Màu nền & bề mặt
  static const Color darkBg = Color(0xFF0E0E10);
  static const Color darkSurface = Color(0xFF1A1A1E);
  static const Color lightBg = Color(0xFFF6F6F4);
  static const Color lookBg = Color(0xFFF7F7F5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // Chữ & đường viền
  static const Color inkPrimary = Color(0xFF141414);
  static const Color inkSecondary = Color(0xFF666666);
  static const Color borderColor = Color(0xFFE5E5E0);
  static const Color accentCrimson = Color(0xFFE91E63);

  static const List<String> availableSizes = ['39', '40', '41', '42', '43'];

  /// Chuyển mã màu hex (`'#FF8F00'` hoặc `'FF8F00'`) thành [Color].
  static Color parseHex(String hex, {Color fallback = inkPrimary}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      return value == null ? fallback : Color(value);
    }
    if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      return value == null ? fallback : Color(value);
    }
    return fallback;
  }

  /// Định dạng giá nguyên kiểu sneaker editorial (vd: `13999` -> `'₹13,999'`).
  static String formatPrice(int amount, {String currencySymbol = '₹'}) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    final sign = amount < 0 ? '-' : '';
    return '$sign$currencySymbol$buffer';
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: inkPrimary,
        onPrimary: Colors.white,
        secondary: accentCrimson,
        surface: surfaceWhite,
        onSurface: inkPrimary,
        outline: borderColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBg,
        foregroundColor: inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: -1.0,
          color: inkPrimary,
        ),
        headlineSmall: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
          color: inkPrimary,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: inkPrimary,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: inkPrimary,
        ),
        bodyMedium: TextStyle(
          color: inkSecondary,
          height: 1.5,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
