import 'package:flutter/material.dart';

import 'controllers/quan_ly_gio_hang.dart';
import 'database/co_so_du_lieu.dart';
import 'models/giay.dart';
import 'screens/trang_quan_tri.dart';
import 'screens/trang_danh_muc.dart';
import 'screens/trang_dong_giay.dart';
import 'screens/trang_noi_bat.dart';
import 'screens/trang_meo_hay.dart';
import 'theme/giao_dien_chung.dart';
import 'widgets/hop_dang_nhap_admin.dart';
import 'widgets/gio_hang.dart';
import 'widgets/thanh_dieu_huong.dart';
import 'widgets/hieu_ung_va_logo.dart';
import 'widgets/menu_ben.dart';
import 'widgets/tra_cuu_don.dart';
import 'widgets/xem_nhanh_giay.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FootshopDbHelper.ensurePlatformInitialized();
  runApp(const FootshopApp());
}

class FootshopApp extends StatefulWidget {
  const FootshopApp({super.key});

  @override
  State<FootshopApp> createState() => _FootshopAppState();
}

class _FootshopAppState extends State<FootshopApp> {
  final CartController _cartController = CartController();

  @override
  void initState() {
    super.initState();
    _cartController.loadCart();
  }

  @override
  void dispose() {
    _cartController.dispose();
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
  int _dataVersion = 0;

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

  void _openOrderLookup() {
    OrderLookupDialog.show(context);
  }

  Future<void> _openAdminLogin() async {
    final ok = await AdminLoginDialog.show(context);
    if (!ok || !mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const AdminScreen()),
    );
    if (!mounted) return;

    // Làm mới dữ liệu cửa hàng & giỏ hàng sau khi rời màn Admin.
    await widget.cartController.loadCart();
    if (!mounted) return;
    setState(() => _dataVersion++);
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
          content: Text('Đã thêm ${shoe.name} (Size $size) vào giỏ hàng.'),
          action: SnackBarAction(
            label: 'XEM GIỎ',
            textColor: Colors.amberAccent,
            onPressed: _openBag,
          ),
        ),
      );
  }

  Widget _buildBody() {
    return switch (_currentPage) {
      FootshopPage.pick => PickScreen(
          key: ValueKey('page_pick_$_dataVersion'),
          onShopShoe: _openQuickSheet,
        ),
      FootshopPage.line => LineScreen(
          key: ValueKey('page_line_$_dataVersion'),
          onViewDetails: _openQuickSheet,
          onQuickAdd: _quickAddDefaultSize,
          onQuickAddWithSize: _quickAddDefaultSize,
        ),
      FootshopPage.ball => BallScreen(
          key: ValueKey('page_ball_$_dataVersion'),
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
        onLookupOrderTap: _openOrderLookup,
        onAdminTap: _openAdminLogin,
        onBagTap: _openBag,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      endDrawer: isDesktop
          ? null
          : NavDrawer(
              currentPage: _currentPage,
              onSelectPage: _goToPage,
              onLookupOrderTap: _openOrderLookup,
              onAdminTap: _openAdminLogin,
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
