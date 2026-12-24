import 'package:flutter/material.dart';

import 'controllers/cart_controller.dart';
import 'database/footshop_db_helper.dart';
import 'models/shoe_model.dart';
import 'screens/ball_screen.dart';
import 'screens/line_screen.dart';
import 'screens/pick_screen.dart';
import 'screens/stories_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/bag_bottom_sheet.dart';
import 'widgets/footshop_app_bar.dart';
import 'widgets/footshop_motion.dart';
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

/// Khung điều hướng chính chứa `FootshopAppBar`, `NavDrawer` và 4 trang:
/// `PICK`, `LINE`, `BALL`, `STORIES`.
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
  String _ballCategory = 'All';

  void _goToPage(FootshopPage page) {
    if (_currentPage == page) return;
    setState(() => _currentPage = page);
  }

  void _openBallWithCategory(String category) {
    setState(() {
      _ballCategory = category;
      _currentPage = FootshopPage.ball;
    });
  }

  void _openBag() {
    BagBottomSheet.show(
      context,
      cartController: widget.cartController,
      onBrowseBall: () => _openBallWithCategory('All'),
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

  Future<void> _quickAddDefaultSize(
    ShoeModel shoe, [
    String size = '41',
  ]) async {
    final shoeId = shoe.id;
    if (shoeId == null) return;

    // Phát hiệu ứng rơi vào hộp giày đặc trưng giống video gốc
    ShoeboxDropOverlay.show(
      context,
      shoeName: shoe.shortName,
      imagePath: shoe.imagePath,
      accentColor: AppTheme.parseHex(shoe.accentColor),
    );

    await widget.cartController.addItem(shoeId: shoeId, size: size);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.inkPrimary,
          duration: const Duration(milliseconds: 1800),
          content: Text('Added ${shoe.name} (Size $size) to bag.'),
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
          key: const ValueKey('page_pick'),
          onShopShoe: _openQuickSheet,
        ),
      FootshopPage.line => LineScreen(
          key: const ValueKey('page_line'),
          onViewDetails: _openQuickSheet,
          onQuickAdd: _quickAddDefaultSize,
          onQuickAddWithSize: _quickAddDefaultSize,
        ),
      FootshopPage.ball => BallScreen(
          key: const ValueKey('page_ball'),
          initialCategory: _ballCategory,
          onSelectShoe: _openQuickSheet,
          onQuickAdd: _quickAddDefaultSize,
        ),
      FootshopPage.stories => const StoriesScreen(
          key: ValueKey('page_stories'),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _currentPage == FootshopPage.pick;
    final isDesktop = AppTheme.isDesktop(context);
    final birdColor = switch (_currentPage) {
      FootshopPage.pick => const Color(0xFFFF8F00),
      FootshopPage.line => const Color(0xFF1E88E5),
      FootshopPage.ball => const Color(0xFF2E7D32),
      FootshopPage.stories => const Color(0xFFD84315),
    };

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? AppTheme.darkBg : Colors.white,
      appBar: FootshopAppBar(
        cartController: widget.cartController,
        isDark: isDark,
        isDesktop: isDesktop,
        birdColor: birdColor,
        currentPage: _currentPage,
        onSelectPage: _goToPage,
        onLogoTap: () => _goToPage(FootshopPage.pick),
        onBagTap: _openBag,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      endDrawer: isDesktop
          ? null
          : NavDrawer(
              currentPage: _currentPage,
              onSelectPage: _goToPage,
            ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.025),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: _buildBody(),
      ),
    );
  }
}
