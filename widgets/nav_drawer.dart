import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Menu ngăn kéo chuyển giữa 7 trang chính (`PICK`, `LOOK`, `LINE`, `BALL`,
/// `PORTRAITS`, `STORIES`, `ROOST`). Không có trang `WALK`.
class NavDrawer extends StatelessWidget {
  const NavDrawer({
    super.key,
    required this.currentPage,
    required this.onSelectPage,
  });

  final FootshopPage currentPage;
  final ValueChanged<FootshopPage> onSelectPage;

  IconData _iconFor(FootshopPage page) {
    return switch (page) {
      FootshopPage.pick => Icons.auto_awesome_outlined,
      FootshopPage.look => Icons.layers_outlined,
      FootshopPage.line => Icons.view_carousel_outlined,
      FootshopPage.ball => Icons.grid_view_rounded,
      FootshopPage.portraits => Icons.photo_library_outlined,
      FootshopPage.stories => Icons.menu_book_outlined,
      FootshopPage.roost => Icons.mail_outline_rounded,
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
                  IconButton(
                    tooltip: 'Close menu',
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
                '7 pages · Local SQLite · Static images only',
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
