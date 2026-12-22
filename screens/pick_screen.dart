import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';

/// Màn hình `PICK` — Hero showcase nền tối với vòng tròn phát sáng `RadialGradient`.
///
/// Hiển thị các đôi `is_featured = 1` từ SQLite bằng `PageView.builder`.
class PickScreen extends StatefulWidget {
  const PickScreen({
    super.key,
    required this.onShopShoe,
    required this.onOpenLook,
    this.initialShoes,
  });

  final ValueChanged<ShoeModel> onShopShoe;
  final VoidCallback onOpenLook;

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<ShoeModel>? initialShoes;

  @override
  State<PickScreen> createState() => _PickScreenState();
}

class _PickScreenState extends State<PickScreen> {
  late final PageController _pageController;
  Future<List<ShoeModel>>? _shoesFuture;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.initialShoes == null) {
      _shoesFuture = FootshopDbHelper.instance.getShoes(featuredOnly: true);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpTo(int index, int count) {
    if (count == 0) return;
    final clamped = index.clamp(0, count - 1);
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 360),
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
        return _buildContent(snapshot.data ?? const []);
      },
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

    return ColoredBox(
      color: AppTheme.darkBg,
      child: Stack(
        children: [
          // Vầng sáng nền dịu đổi màu mượt theo đôi giày đang chọn
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.02),
                  radius: 0.95,
                  colors: [
                    accent.withValues(alpha: 0.28),
                    accent.withValues(alpha: 0.08),
                    AppTheme.darkBg,
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Khối tiêu đề trên cùng
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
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
                      children: [
                        Text(
                          activeShoe.name.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activeShoe.tagline,
                          style: TextStyle(
                            color: Color.lerp(accent, Colors.white, 0.35),
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            height: 1.02,
                            letterSpacing: -1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Khu vực vòng tròn phát sáng + ảnh giày vuốt ngang
                Expanded(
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
                      return _PickHeroSlide(
                        shoe: shoe,
                        accent: shoeAccent,
                        isActive: index == safeIndex,
                        onTap: () => widget.onShopShoe(shoe),
                      );
                    },
                  ),
                ),

                // Thanh CTA, giá bán & dãy chấm chuyển trang dưới cùng
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              key: const Key('pick_shop_button'),
                              onPressed: () => widget.onShopShoe(activeShoe),
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: ctaFg,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                  horizontal: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Shop ${activeShoe.shortName[0]}${activeShoe.shortName.substring(1).toLowerCase()}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            AppTheme.formatPrice(activeShoe.price),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: widget.onOpenLook,
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  Colors.white.withValues(alpha: 0.8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                            icon: const Icon(Icons.layers_outlined, size: 16),
                            label: const Text(
                              'Inspect layers',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Previous shoe',
                            visualDensity: VisualDensity.compact,
                            onPressed: safeIndex > 0
                                ? () => _jumpTo(safeIndex - 1, shoes.length)
                                : null,
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: safeIndex > 0
                                  ? Colors.white
                                  : Colors.white24,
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
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: selected ? 14 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? dotColor
                                        : Colors.white.withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(99),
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
                              size: 18,
                              color: safeIndex < shoes.length - 1
                                  ? Colors.white
                                  : Colors.white24,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickHeroSlide extends StatelessWidget {
  const _PickHeroSlide({
    required this.shoe,
    required this.accent,
    required this.isActive,
    required this.onTap,
  });

  final ShoeModel shoe;
  final Color accent;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final circleSize =
                (constraints.maxWidth * 0.72).clamp(200.0, 310.0);
            final shoeWidth = (constraints.maxWidth * 0.90).clamp(250.0, 390.0);

            return Stack(
              alignment: Alignment.center,
              children: [
                // Vòng tròn ánh sáng rực rỡ kiểu mặt trời ở trang PICK
                AnimatedScale(
                  scale: isActive ? 1.0 : 0.88,
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Color.lerp(accent, Colors.white, 0.25)!,
                          accent,
                          accent.withValues(alpha: 0.75),
                        ],
                        stops: const [0.0, 0.72, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.55),
                          blurRadius: 48,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
                // Đôi giày xoay nghiêng mũi hướng lên giống video gốc
                AnimatedScale(
                  scale: isActive ? 1.0 : 0.86,
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                  child: Transform.rotate(
                    angle: -0.20,
                    child: SizedBox(
                      width: shoeWidth,
                      height: shoeWidth,
                      child: Image.asset(
                        shoe.imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.directions_run_rounded,
                          size: 96,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
