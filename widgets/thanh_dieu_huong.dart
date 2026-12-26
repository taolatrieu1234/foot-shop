import 'package:flutter/material.dart';

import '../controllers/quan_ly_gio_hang.dart';
import '../theme/giao_dien_chung.dart';
import 'hieu_ung_va_logo.dart';

/// Thanh điều hướng trên cùng theo đúng phong cách video gốc (00:02–00:53):
/// - **Desktop (`>= 900px`)**: 1 hàng duy nhất — Logo `FOOTSHOP` trái, 5 tab
///   chữ condensed nghiêng giữa, đường dây mảnh uốn lượn ngang bên dưới kèm
///   chú chim nhỏ đậu trượt theo tab đang chọn, icon giỏ hàng phải.
/// - **Mobile (`< 900px`)**: 2 hàng gọn kèm nút menu hamburger.
class FootshopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FootshopAppBar({
    super.key,
    required this.cartController,
    required this.isDark,
    required this.onLogoTap,
    required this.onBagTap,
    required this.onMenuTap,
    this.onLookupOrderTap,
    this.onAdminTap,
    this.isDesktop = false,
    this.birdColor = AppTheme.accentCrimson,
    this.currentPage,
    this.onSelectPage,
  });

  final CartController cartController;
  final bool isDark;
  final bool isDesktop;
  final Color birdColor;
  final VoidCallback onLogoTap;
  final VoidCallback onBagTap;
  final VoidCallback onMenuTap;
  final VoidCallback? onLookupOrderTap;
  final VoidCallback? onAdminTap;
  final FootshopPage? currentPage;
  final ValueChanged<FootshopPage>? onSelectPage;

  @override
  Size get preferredSize =>
      Size.fromHeight(isDesktop ? 68 : (onSelectPage != null ? 98 : 58));

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? AppTheme.darkBg : Colors.white;
    final fgColor = isDark ? Colors.white : AppTheme.inkPrimary;
    final wireColor = isDark
        ? Colors.white.withValues(alpha: 0.36)
        : AppTheme.inkPrimary.withValues(alpha: 0.22);

    return Container(
      color: bgColor,
      child: SafeArea(
        bottom: false,
        child: isDesktop
            ? _buildDesktopBar(bgColor, fgColor, wireColor)
            : _buildMobileBar(bgColor, fgColor, wireColor),
      ),
    );
  }

  Widget _buildDesktopBar(Color bgColor, Color fgColor, Color wireColor) {
    final pages = FootshopPage.values;
    final activeIdx = currentPage == null
        ? 0
        : pages.indexOf(currentPage!).clamp(0, pages.length - 1);

    return SizedBox(
      height: 68,
      child: Stack(
        children: [
          // Đường dây mảnh hơi võng ngang suốt dưới các tab giống video gốc
          Positioned(
            left: 112,
            right: (onAdminTap != null && onLookupOrderTap != null)
                ? 162
                : (onAdminTap != null || onLookupOrderTap != null)
                    ? 118
                    : 76,
            bottom: 10,
            height: 16,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WireLinePainter(color: wireColor),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Logo giày FOOTSHOP bên trái
                InkWell(
                  onTap: onLogoTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: FootshopLogoMark(color: fgColor, size: 30),
                  ),
                ),

                // 5 tab căn giữa + chú chim đậu trượt mượt phía trên tab đang chọn
                Expanded(
                  child: onSelectPage == null
                      ? const SizedBox.shrink()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            const maxTabsW = 620.0;
                            final barW =
                                constraints.maxWidth.clamp(320.0, maxTabsW);
                            final slotW = barW / pages.length;
                            final birdLeft = (slotW * activeIdx) +
                                (slotW * 0.5) -
                                11.0;

                            return Center(
                              child: SizedBox(
                                width: barW,
                                height: 68,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AnimatedPositioned(
                                      duration:
                                          const Duration(milliseconds: 360),
                                      curve: Curves.easeOutCubic,
                                      left: birdLeft,
                                      top: 8,
                                      child: FloatingMotion(
                                        floatAmplitude: 1.6,
                                        tiltAmplitude: 0.04,
                                        duration:
                                            const Duration(milliseconds: 2200),
                                        child: PerchedBirdMark(
                                          accentColor: birdColor,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    Positioned.fill(
                                      top: 22,
                                      bottom: 14,
                                      child: Row(
                                        children: [
                                          for (var i = 0; i < pages.length; i++)
                                            Expanded(
                                              child: _EditorialTabButton(
                                                label: pages[i].label,
                                                selected: i == activeIdx,
                                                isDark: isDark,
                                                onTap: () =>
                                                    onSelectPage!(pages[i]),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                // Tra cứu đơn hàng + avatar Admin + icon giỏ hàng (không hiện menu hamburger trên Desktop)
                if (onLookupOrderTap != null)
                  IconButton(
                    key: const Key('footshop_lookup_order_button'),
                    tooltip: 'Tra cứu đơn hàng',
                    onPressed: onLookupOrderTap,
                    icon: Icon(
                      Icons.receipt_long_outlined,
                      size: 22,
                      color: fgColor,
                    ),
                  ),
                if (onAdminTap != null) ...[
                  _AdminAvatarButton(fgColor: fgColor, onTap: onAdminTap!),
                  const SizedBox(width: 4),
                ],
                _BagIconButton(
                  cartController: cartController,
                  bgColor: bgColor,
                  fgColor: fgColor,
                  onTap: onBagTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBar(Color bgColor, Color fgColor, Color wireColor) {
    final pages = FootshopPage.values;
    final activeIdx = currentPage == null
        ? 0
        : pages.indexOf(currentPage!).clamp(0, pages.length - 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                InkWell(
                  onTap: onLogoTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: FootshopLogoMark(color: fgColor, size: 26),
                  ),
                ),
                const Spacer(),
                if (onLookupOrderTap != null)
                  IconButton(
                    tooltip: 'Tra cứu đơn hàng',
                    onPressed: onLookupOrderTap,
                    icon: Icon(
                      Icons.receipt_long_outlined,
                      size: 22,
                      color: fgColor,
                    ),
                  ),
                if (onAdminTap != null)
                  _AdminAvatarButton(fgColor: fgColor, onTap: onAdminTap!),
                _BagIconButton(
                  cartController: cartController,
                  bgColor: bgColor,
                  fgColor: fgColor,
                  onTap: onBagTap,
                ),
                IconButton(
                  key: const Key('footshop_menu_button'),
                  tooltip: 'Menu',
                  onPressed: onMenuTap,
                  icon: Icon(Icons.menu_rounded, color: fgColor, size: 25),
                ),
              ],
            ),
          ),
        ),
        if (onSelectPage != null)
          SizedBox(
            height: 44,
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 4,
                  height: 8,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _WireLinePainter(color: wireColor),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final slotW = (constraints.maxWidth - 20) / pages.length;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          left: 10 + (slotW * activeIdx) + (slotW * 0.5) - 9,
                          top: 0,
                          child: PerchedBirdMark(
                            accentColor: birdColor,
                            size: 13,
                          ),
                        ),
                        Positioned.fill(
                          top: 12,
                          bottom: 6,
                          left: 10,
                          right: 10,
                          child: Row(
                            children: [
                              for (var i = 0; i < pages.length; i++)
                                Expanded(
                                  child: _EditorialTabButton(
                                    label: pages[i].label,
                                    selected: i == activeIdx,
                                    isDark: isDark,
                                    fontSize: 12,
                                    onTap: () => onSelectPage!(pages[i]),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EditorialTabButton extends StatelessWidget {
  const _EditorialTabButton({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
    this.fontSize = 14,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? Colors.white : AppTheme.inkPrimary;
    final mutedColor = isDark
        ? Colors.white.withValues(alpha: 0.55)
        : AppTheme.inkPrimary.withValues(alpha: 0.48);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 220),
          style: AppTheme.displayStyle(
            fontSize: fontSize,
            color: selected ? activeColor : mutedColor,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
            letterSpacing: selected ? 1.1 : 0.8,
          ),
          child: Text(label, maxLines: 1, overflow: TextOverflow.fade),
        ),
      ),
    );
  }
}

class _AdminAvatarButton extends StatelessWidget {
  const _AdminAvatarButton({
    required this.fgColor,
    required this.onTap,
  });

  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('footshop_admin_button'),
      tooltip: 'Đăng nhập Admin',
      onPressed: onTap,
      icon: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: fgColor.withValues(alpha: 0.55),
            width: 1.4,
          ),
        ),
        child: Icon(Icons.person_outline_rounded, size: 17, color: fgColor),
      ),
    );
  }
}

class _BagIconButton extends StatelessWidget {
  const _BagIconButton({
    required this.cartController,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });

  final CartController cartController;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cartController,
      builder: (context, _) {
        final count = cartController.totalItems;
        return IconButton(
          key: const Key('footshop_bag_button'),
          tooltip: 'Giỏ hàng',
          onPressed: onTap,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.shopping_bag_rounded, color: fgColor, size: 24),
              if (count > 0)
                Positioned(
                  right: -7,
                  top: -6,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(count),
                    tween: Tween(begin: 1.45, end: 1.0),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Container(
                      key: const Key('footshop_bag_badge'),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentCrimson,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: bgColor, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WireLinePainter extends CustomPainter {
  const _WireLinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.92,
        size.width,
        size.height * 0.28,
      );
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _WireLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
