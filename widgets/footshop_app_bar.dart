import 'package:flutter/material.dart';

import '../controllers/cart_controller.dart';
import '../theme/app_theme.dart';

/// Thanh điều hướng trên cùng dùng chung cho mọi màn hình FOOTSHOP.
///
/// Tự đổi tông tối/sáng theo cờ [isDark] (trang `PICK` dùng nền tối).
class FootshopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FootshopAppBar({
    super.key,
    required this.cartController,
    required this.isDark,
    required this.onLogoTap,
    required this.onBagTap,
    required this.onMenuTap,
  });

  final CartController cartController;
  final bool isDark;
  final VoidCallback onLogoTap;
  final VoidCallback onBagTap;
  final VoidCallback onMenuTap;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final fgColor = isDark ? Colors.white : AppTheme.inkPrimary;
    final dividerColor =
        isDark ? Colors.white.withValues(alpha: 0.12) : AppTheme.borderColor;

    return AppBar(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: dividerColor),
      ),
      title: InkWell(
        onTap: onLogoTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.directions_run_rounded, size: 22, color: fgColor),
              const SizedBox(width: 8),
              Text(
                'FOOTSHOP',
                style: TextStyle(
                  color: fgColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        ListenableBuilder(
          listenable: cartController,
          builder: (context, _) {
            final count = cartController.totalItems;
            return IconButton(
              key: const Key('footshop_bag_button'),
              tooltip: 'In the bag',
              onPressed: onBagTap,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.shopping_bag_outlined, color: fgColor, size: 24),
                  if (count > 0)
                    Positioned(
                      right: -6,
                      top: -5,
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
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        IconButton(
          key: const Key('footshop_menu_button'),
          tooltip: 'Menu',
          onPressed: onMenuTap,
          icon: Icon(Icons.menu_rounded, color: fgColor, size: 26),
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}
