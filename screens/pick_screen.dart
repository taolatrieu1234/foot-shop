import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';
import '../widgets/footshop_motion.dart';
import '../widgets/shoe_3d_viewer.dart';

/// Màn hình `PICK` — Hero showcase nền tối giống video gốc (00:02–00:05):
/// - **Desktop (`>= 900px`)**: bố cục 2 cột (chữ condensed nghiêng + nút vuông trái,
///   vầng sáng tròn phát quang + giày 3D phải).
/// - **Dải sàn phản chiếu** sáng mảnh ở đáy soi bóng vầng hào quang mặt trời.
class PickScreen extends StatefulWidget {
  const PickScreen({
    super.key,
    required this.onShopShoe,
    this.initialShoes,
  });

  final ValueChanged<ShoeModel> onShopShoe;

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<ShoeModel>? initialShoes;

  @override
  State<PickScreen> createState() => _PickScreenState();
}

class _PickScreenState extends State<PickScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _haloController;
  Future<List<ShoeModel>>? _shoesFuture;
  int _activeIndex = 0;
  double _pageOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController()
      ..addListener(() {
        if (_pageController.hasClients && _pageController.page != null) {
          setState(() => _pageOffset = _pageController.page!);
        }
      });
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    if (!isFootshopTestEnv) {
      _haloController.repeat(reverse: true);
    }

    if (widget.initialShoes == null) {
      _shoesFuture = FootshopDbHelper.instance.getShoes(featuredOnly: true);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _haloController.dispose();
    super.dispose();
  }

  void _jumpTo(int index, int count) {
    if (count == 0) return;
    final clamped = index.clamp(0, count - 1);
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  Color _readableOn(Color bg) {
    return bg.computeLuminance() > 0.52 ? AppTheme.inkPrimary : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialShoes != null) {
      return _buildContent(widget.initialShoes!);
    }
    return FutureBuilder<List<ShoeModel>>(
      future: _shoesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load featured shoes:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          );
        }
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildHeadlineBlock(ShoeModel activeShoe, Color accent, double size) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.14),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: Column(
        key: ValueKey(activeShoe.slug),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            activeShoe.name.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            activeShoe.tagline,
            style: AppTheme.displayStyle(
              fontSize: size,
              color: Color.lerp(accent, Colors.white, 0.20)!,
              height: 0.90,
              letterSpacing: -1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaRow(ShoeModel activeShoe, Color accent, Color ctaFg) {
    final label =
        'Shop ${activeShoe.shortName[0]}${activeShoe.shortName.substring(1).toLowerCase()}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(
          key: const Key('pick_shop_button'),
          onPressed: () => widget.onShopShoe(activeShoe),
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: ctaFg,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          child: Text(
            label,
            style: AppTheme.displayStyle(
              fontSize: 16,
              color: ctaFg,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: Text(
            AppTheme.formatPrice(activeShoe.price),
            key: ValueKey(activeShoe.price),
            style: AppTheme.displayStyle(
              fontSize: 26,
              color: Colors.white,
              fontStyle: FontStyle.normal,
              letterSpacing: -0.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDotsNav(List<ShoeModel> shoes, int safeIndex) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Previous shoe',
          visualDensity: VisualDensity.compact,
          onPressed: safeIndex > 0
              ? () => _jumpTo(safeIndex - 1, shoes.length)
              : null,
          icon: Icon(
            Icons.arrow_back_rounded,
            size: 16,
            color: safeIndex > 0 ? Colors.white : Colors.white24,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(shoes.length, (i) {
            final dotColor = AppTheme.parseHex(
              shoes[i].accentColor,
              fallback: Colors.white,
            );
            final selected = i == safeIndex;
            return GestureDetector(
              onTap: () => _jumpTo(i, shoes.length),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: selected ? 14 : 7,
                height: selected ? 14 : 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? dotColor
                      : dotColor.withValues(alpha: 0.45),
                  border: selected
                      ? Border.all(color: Colors.white, width: 1.5)
                      : null,
                ),
              ),
            );
          }),
        ),
        IconButton(
          tooltip: 'Next shoe',
          visualDensity: VisualDensity.compact,
          onPressed: safeIndex < shoes.length - 1
              ? () => _jumpTo(safeIndex + 1, shoes.length)
              : null,
          icon: Icon(
            Icons.arrow_forward_rounded,
            size: 16,
            color: safeIndex < shoes.length - 1 ? Colors.white : Colors.white24,
          ),
        ),
      ],
    );
  }

  Widget _buildContent(List<ShoeModel> shoes) {
    if (shoes.isEmpty) {
      return const Center(
        child: Text(
          'No featured shoes found in SQLite.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final safeIndex = _activeIndex.clamp(0, shoes.length - 1);
    final activeShoe = shoes[safeIndex];
    final accent = AppTheme.parseHex(
      activeShoe.accentColor,
      fallback: AppTheme.accentCrimson,
    );
    final ctaFg = _readableOn(accent);
    final isDesktop = AppTheme.isDesktop(context);

    return ColoredBox(
      color: AppTheme.darkBg,
      child: Stack(
        children: [
          // Hào quang nền rộng đổi màu mượt theo đôi giày đang chọn
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 480),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(isDesktop ? 0.30 : 0.0, 0.05),
                  radius: 1.0,
                  colors: [
                    accent.withValues(alpha: 0.38),
                    accent.withValues(alpha: 0.12),
                    AppTheme.darkBg,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          // Dải sàn tối bóng phản chiếu vầng sáng mặt trời ở đáy giống video (00:02–00:05)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: isDesktop ? 88 : 66,
            child: IgnorePointer(
              child: _FloorHorizonStrip(
                accent: accent,
                sunCenterX: isDesktop ? 0.66 : 0.50,
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: isDesktop
                ? _buildDesktopLayout(shoes, activeShoe, safeIndex, accent, ctaFg)
                : _buildMobileLayout(shoes, activeShoe, safeIndex, accent, ctaFg),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(
    List<ShoeModel> shoes,
    ShoeModel activeShoe,
    int safeIndex,
    Color accent,
    Color ctaFg,
  ) {
    return Stack(
      children: [
        // Cột phải: Vòng tròn phát sáng & đôi giày 3D xoay 360°
        Positioned.fill(
          child: Row(
            children: [
              const Spacer(flex: 38),
              Expanded(
                flex: 62,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 52),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: shoes.length,
                    onPageChanged: (index) =>
                        setState(() => _activeIndex = index),
                    itemBuilder: (context, index) {
                      final shoe = shoes[index];
                      final shoeAccent = AppTheme.parseHex(
                        shoe.accentColor,
                        fallback: AppTheme.accentCrimson,
                      );
                      final delta = (index - _pageOffset).clamp(-1.0, 1.0);
                      return _PickHeroSlide(
                        shoe: shoe,
                        accent: shoeAccent,
                        delta: delta,
                        isActive: index == safeIndex,
                        haloAnimation: _haloController,
                        isDesktop: true,
                        onTap: () => widget.onShopShoe(shoe),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        // Cột trái: Tiêu đề condensed nghiêng cực lớn + nút chữ nhật sắc cạnh + giá
        Positioned(
          left: 56,
          top: 0,
          bottom: 52,
          width: MediaQuery.sizeOf(context).width * 0.44,
          child: IgnorePointer(
            ignoring: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildHeadlineBlock(activeShoe, accent, 86),
                const SizedBox(height: 28),
                _buildCtaRow(activeShoe, accent, ctaFg),
              ],
            ),
          ),
        ),

        // Thanh chấm & mũi tên sát góc dưới phải trên dải sàn
        Positioned(
          right: 28,
          bottom: 14,
          child: _buildDotsNav(shoes, safeIndex),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    List<ShoeModel> shoes,
    ShoeModel activeShoe,
    int safeIndex,
    Color accent,
    Color ctaFg,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
          child: _buildHeadlineBlock(activeShoe, accent, 46),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: shoes.length,
            onPageChanged: (index) => setState(() => _activeIndex = index),
            itemBuilder: (context, index) {
              final shoe = shoes[index];
              final shoeAccent = AppTheme.parseHex(
                shoe.accentColor,
                fallback: AppTheme.accentCrimson,
              );
              final delta = (index - _pageOffset).clamp(-1.0, 1.0);
              return _PickHeroSlide(
                shoe: shoe,
                accent: shoeAccent,
                delta: delta,
                isActive: index == safeIndex,
                haloAnimation: _haloController,
                isDesktop: false,
                onTap: () => widget.onShopShoe(shoe),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCtaRow(activeShoe, accent, ctaFg),
              const SizedBox(height: 8),
              Center(child: _buildDotsNav(shoes, safeIndex)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dải sàn tối bóng nhẹ phản chiếu vầng sáng mặt trời ở đáy màn hình `PICK`.
class _FloorHorizonStrip extends StatelessWidget {
  const _FloorHorizonStrip({
    required this.accent,
    required this.sunCenterX,
  });

  final Color accent;
  final double sunCenterX;

  @override
  Widget build(BuildContext context) {
    final alignX = (sunCenterX - 0.5) * 2.0;
    return Stack(
      children: [
        // Nền sàn tối bóng với vệt phản chiếu màu accent tỏa ra từ điểm dưới mặt trời
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 480),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(alignX, -0.85),
                  radius: 0.72,
                  colors: [
                    Color.lerp(accent, Colors.white, 0.35)!
                        .withValues(alpha: 0.46),
                    accent.withValues(alpha: 0.14),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
          ),
        ),
        // Đường chân trời sáng mảnh
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 1.4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  accent.withValues(alpha: 0.55),
                  Color.lerp(accent, Colors.white, 0.6)!.withValues(alpha: 0.85),
                  accent.withValues(alpha: 0.55),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.25, 0.62, 0.86, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickHeroSlide extends StatelessWidget {
  const _PickHeroSlide({
    required this.shoe,
    required this.accent,
    required this.delta,
    required this.isActive,
    required this.haloAnimation,
    required this.isDesktop,
    required this.onTap,
  });

  final ShoeModel shoe;
  final Color accent;
  final double delta;
  final bool isActive;
  final Animation<double> haloAnimation;
  final bool isDesktop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final absDelta = delta.abs();
    final scrollScale = (1.0 - absDelta * 0.22).clamp(0.75, 1.0);
    final scrollOpacity = (1.0 - absDelta * 0.45).clamp(0.35, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxDim = constraints.maxHeight < constraints.maxWidth
                ? constraints.maxHeight
                : constraints.maxWidth;
            final circleSize = isDesktop
                ? (maxDim * 0.78).clamp(240.0, 460.0)
                : (constraints.maxWidth * 0.72).clamp(200.0, 315.0);
            final shoeWidth = isDesktop
                ? (maxDim * 0.96).clamp(300.0, 560.0)
                : (constraints.maxWidth * 0.92).clamp(260.0, 400.0);

            return Opacity(
              opacity: scrollOpacity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Vòng tròn mặt trời phát sáng thở nhịp nhẹ
                  AnimatedBuilder(
                    animation: haloAnimation,
                    builder: (context, child) {
                      final pulse = 0.96 + (haloAnimation.value * 0.06);
                      return Transform.translate(
                        offset: Offset(-delta * 36, 0),
                        child: Transform.scale(
                          scale: scrollScale * pulse,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      width: circleSize,
                      height: circleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(-0.15, -0.15),
                          colors: [
                            Color.lerp(accent, Colors.white, 0.55)!,
                            accent,
                            accent.withValues(alpha: 0.72),
                          ],
                          stops: const [0.0, 0.65, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.72),
                            blurRadius: 68,
                            spreadRadius: 14,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Đôi giày thuần 3D xoay 360° (không vẽ ảnh 2D)
                  SizedBox(
                    width: shoeWidth,
                    height: shoeWidth * 0.84,
                    child: Shoe3DViewer(
                      key: ValueKey('pick_3d_${shoe.slug}'),
                      modelPath: shoe.modelPath,
                      accentColor: accent,
                      autoRotate: isActive,
                      enableTouch: isActive,
                      darkSurface: true,
                      showControls: isActive,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
