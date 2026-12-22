import 'package:flutter/material.dart';

import 'controllers/cart_controller.dart';
import 'database/footshop_db_helper.dart';
import 'models/shoe_model.dart';
import 'screens/line_screen.dart';
import 'screens/look_screen.dart';
import 'screens/pick_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/bag_bottom_sheet.dart';
import 'widgets/footshop_app_bar.dart';
import 'widgets/nav_drawer.dart';
import 'widgets/shoe_quick_sheet.dart';

/// Điểm vào (Entry point) riêng của ứng dụng FOOTSHOP / ROOST.
///
/// Chạy bằng: `flutter run -t lib/footshop/main_footshop.dart`
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FootshopDbHelper.ensurePlatformInitialized();
  runApp(const FootshopApp());
}

class FootshopApp extends StatefulWidget {
  const FootshopApp({super.key, this.cartController});

  /// Cho phép truyền controller giả/riêng khi viết widget test.
  final CartController? cartController;

  @override
  State<FootshopApp> createState() => _FootshopAppState();
}

class _FootshopAppState extends State<FootshopApp> {
  late final CartController _cartController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.cartController == null;
    _cartController = widget.cartController ?? CartController();
    _cartController.loadCart();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _cartController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FOOTSHOP / ROOST',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: FootshopShellScreen(cartController: _cartController),
    );
  }
}

/// Khung điều hướng chung chứa `FootshopAppBar`, `NavDrawer` và vùng hiển thị 7 trang.
///
/// Ở Giai đoạn 2, phần thân các trang hiển thị khung xem thử nối SQLite thật để
/// kiểm tra luồng điều hướng, chọn size, giỏ hàng và `CHECK OUT` trước khi lắp
/// đầy đủ các màn hình chi tiết ở Giai đoạn 3 & 4.
class FootshopShellScreen extends StatefulWidget {
  const FootshopShellScreen({
    super.key,
    required this.cartController,
  });

  final CartController cartController;

  @override
  State<FootshopShellScreen> createState() => _FootshopShellScreenState();
}

class _FootshopShellScreenState extends State<FootshopShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  FootshopPage _currentPage = FootshopPage.pick;
  late final Future<List<ShoeModel>> _shoesFuture;

  @override
  void initState() {
    super.initState();
    _shoesFuture = FootshopDbHelper.instance.getShoes();
  }

  void _goToPage(FootshopPage page) {
    if (_currentPage == page) return;
    setState(() => _currentPage = page);
  }

  void _openBag() {
    BagBottomSheet.show(
      context,
      cartController: widget.cartController,
      onBrowseBall: () => _goToPage(FootshopPage.ball),
    );
  }

  void _openQuickSheet(ShoeModel shoe) {
    ShoeQuickSheet.show(
      context,
      shoe: shoe,
      cartController: widget.cartController,
      onOpenBag: _openBag,
    );
  }

  Future<void> _quickAddDefaultSize(ShoeModel shoe) async {
    final shoeId = shoe.id;
    if (shoeId == null) return;
    await widget.cartController.addItem(shoeId: shoeId, size: '41');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.inkPrimary,
          content: Text('Added ${shoe.name} (Size 41) to bag.'),
          action: SnackBarAction(
            label: 'VIEW BAG',
            textColor: Colors.amberAccent,
            onPressed: _openBag,
          ),
        ),
      );
  }

  Widget _buildBody() {
    return switch (_currentPage) {
      FootshopPage.pick => PickScreen(
          onShopShoe: _openQuickSheet,
          onOpenLook: () => _goToPage(FootshopPage.look),
        ),
      FootshopPage.look => LookScreen(
          onAddToBag: _quickAddDefaultSize,
        ),
      FootshopPage.line => LineScreen(
          onViewDetails: _openQuickSheet,
          onQuickAdd: _quickAddDefaultSize,
        ),
      _ => _StageTwoPreviewBody(
          page: _currentPage,
          shoesFuture: _shoesFuture,
          onOpenQuickSheet: _openQuickSheet,
          onNavigate: _goToPage,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _currentPage == FootshopPage.pick;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: FootshopAppBar(
        cartController: widget.cartController,
        isDark: isDark,
        onLogoTap: () => _goToPage(FootshopPage.pick),
        onBagTap: _openBag,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      endDrawer: NavDrawer(
        currentPage: _currentPage,
        onSelectPage: _goToPage,
      ),
      body: _buildBody(),
    );
  }
}

class _StageTwoPreviewBody extends StatelessWidget {
  const _StageTwoPreviewBody({
    required this.page,
    required this.shoesFuture,
    required this.onOpenQuickSheet,
    required this.onNavigate,
  });

  final FootshopPage page;
  final Future<List<ShoeModel>> shoesFuture;
  final ValueChanged<ShoeModel> onOpenQuickSheet;
  final ValueChanged<FootshopPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final isDark = page == FootshopPage.pick;
    final titleColor = isDark ? Colors.white : AppTheme.inkPrimary;
    final subtitleColor =
        isDark ? Colors.white.withValues(alpha: 0.72) : AppTheme.inkSecondary;

    return FutureBuilder<List<ShoeModel>>(
      future: shoesFuture,
      builder: (context, snapshot) {
        final shoes = snapshot.data ?? const [];
        final featured = shoes.where((s) => s.isFeatured).toList();
        final previewList = page == FootshopPage.pick ? featured : shoes;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  page.label,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${page.subtitle} · Shell preview (Phase 2)',
                  style: TextStyle(fontSize: 14, color: subtitleColor),
                ),
                const SizedBox(height: 16),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (previewList.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        'No shoes loaded from SQLite.',
                        style: TextStyle(color: subtitleColor),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: previewList.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final shoe = previewList[index];
                        final accent = AppTheme.parseHex(shoe.accentColor);
                        return Material(
                          color: isDark
                              ? AppTheme.darkSurface
                              : AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => onOpenQuickSheet(shoe),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.1)
                                      : AppTheme.borderColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 52,
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Image.asset(
                                      shoe.imagePath,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.directions_run_rounded,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          shoe.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: titleColor,
                                          ),
                                        ),
                                        Text(
                                          '${shoe.category} · ${AppTheme.formatPrice(shoe.price)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: subtitleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.add_shopping_cart_rounded,
                                    color: titleColor,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final target in [FootshopPage.pick, FootshopPage.ball])
                      if (target != page)
                        OutlinedButton(
                          onPressed: () => onNavigate(target),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: titleColor,
                            side: BorderSide(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : AppTheme.borderColor,
                            ),
                          ),
                          child: Text('Go to ${target.label}'),
                        ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
