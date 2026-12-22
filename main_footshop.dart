import 'package:flutter/material.dart';

import 'controllers/cart_controller.dart';
import 'database/footshop_db_helper.dart';
import 'models/shoe_model.dart';
import 'screens/ball_screen.dart';
import 'screens/line_screen.dart';
import 'screens/look_screen.dart';
import 'screens/pick_screen.dart';
import 'screens/portraits_screen.dart';
import 'screens/roost_screen.dart';
import 'screens/stories_screen.dart';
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

/// Khung điều hướng chính chứa `FootshopAppBar`, `NavDrawer` và đủ 7 trang:
/// `PICK`, `LOOK`, `LINE`, `BALL`, `PORTRAITS`, `STORIES`, `ROOST`.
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

  Future<void> _openShoeById(int shoeId) async {
    final shoe = await FootshopDbHelper.instance.getShoeById(shoeId);
    if (!mounted || shoe == null) return;
    _openQuickSheet(shoe);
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
      FootshopPage.ball => BallScreen(
          initialCategory: _ballCategory,
          onSelectShoe: _openQuickSheet,
          onQuickAdd: _quickAddDefaultSize,
        ),
      FootshopPage.portraits => PortraitsScreen(
          onShopShoeId: _openShoeById,
        ),
      FootshopPage.stories => const StoriesScreen(),
      FootshopPage.roost => RoostScreen(
          onNavigate: _goToPage,
          onSelectBallCategory: _openBallWithCategory,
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
