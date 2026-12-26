import 'package:flutter/material.dart';

import '../theme/giao_dien_chung.dart';

/// Menu ngăn kéo chuyển giữa 4 trang chính (`PICK`, `LINE`, `BALL`, `STORIES`).
/// Đã loại bỏ `WALK`, `LOOK`, `PORTRAITS`, và `ROOST`.
class NavDrawer extends StatelessWidget {
  const NavDrawer({
    super.key,
    required this.currentPage,
    required this.onSelectPage,
    this.onLookupOrderTap,
    this.onAdminTap,
  });

  final FootshopPage currentPage;
  final ValueChanged<FootshopPage> onSelectPage;
  final VoidCallback? onLookupOrderTap;
  final VoidCallback? onAdminTap;

  IconData _iconFor(FootshopPage page) {
    return switch (page) {
      FootshopPage.pick => Icons.auto_awesome_outlined,
      FootshopPage.line => Icons.view_carousel_outlined,
      FootshopPage.ball => Icons.grid_view_rounded,
      FootshopPage.stories => Icons.menu_book_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.lightBg,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FOOTSHOP',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'ROOST EDITION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onLookupOrderTap != null)
                    IconButton(
                      tooltip: 'Tra cứu đơn hàng',
                      onPressed: () {
                        Navigator.of(context).pop();
                        onLookupOrderTap!();
                      },
                      icon: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  if (onAdminTap != null)
                    IconButton(
                      key: const Key('drawer_admin_button'),
                      tooltip: 'Đăng nhập Admin',
                      onPressed: () {
                        Navigator.of(context).pop();
                        onAdminTap!();
                      },
                      icon: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.inkPrimary.withValues(alpha: 0.55),
                            width: 1.4,
                          ),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Đóng menu',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: FootshopPage.values.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final page = FootshopPage.values[index];
                  final selected = page == currentPage;
                  return Material(
                    color: selected ? AppTheme.inkPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        _iconFor(page),
                        color: selected ? Colors.white : AppTheme.inkPrimary,
                      ),
                      title: Text(
                        page.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: selected ? Colors.white : AppTheme.inkPrimary,
                        ),
                      ),
                      subtitle: Text(
                        page.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected
                              ? Colors.white.withValues(alpha: 0.78)
                              : AppTheme.inkSecondary,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectPage(page);
                      },
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '4 trang · SQLite cục bộ · Xem 3D',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
