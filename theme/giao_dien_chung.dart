import 'package:flutter/material.dart';

/// Danh sách 4 trang chính đang hoạt động của ứng dụng FOOTSHOP.
///
/// Đã loại bỏ `WALK`, `LOOK`, `PORTRAITS`, và `ROOST`.
enum FootshopPage {
  pick('NỔI BẬT', 'Sản phẩm nổi bật'),
  line('DÒNG GIÀY', 'Lướt ngang xem mẫu'),
  ball('DANH MỤC', 'Tìm kiếm & lọc'),
  stories('MẸO HAY', 'Ghi chú & chăm giày');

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
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // Chữ & đường viền
  static const Color inkPrimary = Color(0xFF141414);
  static const Color inkSecondary = Color(0xFF666666);
  static const Color borderColor = Color(0xFFE5E5E0);
  static const Color accentCrimson = Color(0xFFE91E63);

  static const List<String> availableSizes = ['39', '40', '41', '42', '43'];
  static const double desktopBreakpoint = 900.0;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  /// Nhãn tiếng Việt hiển thị cho các giá trị phân loại lưu trong SQLite.
  static String categoryLabel(String category) {
    return switch (category) {
      'All' => 'Tất cả',
      'High' => 'Cổ cao',
      'Low' => 'Cổ thấp',
      'Boots' => 'Bốt',
      _ => category,
    };
  }

  /// Kiểu chữ condensed đậm nghiêng đồng bộ phong cách tạp chí streetwear trong video gốc.
  static TextStyle displayStyle({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w900,
    FontStyle fontStyle = FontStyle.italic,
    double letterSpacing = -0.4,
    double height = 0.96,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
      fontFamilyFallback: const [
        'Barlow Condensed',
        'Oswald',
        'Bahnschrift Condensed',
        'Arial Narrow',
        'Impact',
        'sans-serif-condensed',
      ],
    );
  }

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

  /// Định dạng giá nguyên phân cách hàng nghìn (vd: `13999` -> `'13,999'`).
  static String formatPrice(int amount, {String currencySymbol = ''}) {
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
