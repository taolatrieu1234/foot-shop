import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';

/// Màn hình `LINE` — Trưng bày toàn bộ bộ sưu tập dạng carousel ngang `PageView`.
///
/// Hiển thị tên mẫu giày in hoa cực lớn ở nền sau, đế elip mềm vẽ bằng Flutter
/// dưới mỗi đôi giày ngang phẳng.
class LineScreen extends StatefulWidget {
  const LineScreen({
    super.key,
    required this.onViewDetails,
    required this.onQuickAdd,
    this.initialShoes,
  });

  final ValueChanged<ShoeModel> onViewDetails;
  final ValueChanged<ShoeModel> onQuickAdd;

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<ShoeModel>? initialShoes;

  @override
  State<LineScreen> createState() => _LineScreenState();
}

class _LineScreenState extends State<LineScreen> {
  late final PageController _pageController;
  Future<List<ShoeModel>>? _shoesFuture;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.82);
    if (widget.initialShoes == null) {
      _shoesFuture = FootshopDbHelper.instance.getShoes();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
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
          return const Center(child: CircularProgressIndicator());
        }
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildContent(List<ShoeModel> shoes) {
    if (shoes.isEmpty) {
      return const Center(
        child: Text(
          'No shoes found in SQLite.',
          style: TextStyle(color: AppTheme.inkSecondary),
        ),
      );
    }

    final safeIdx = _activeIndex.clamp(0, shoes.length - 1);
    final activeShoe = shoes[safeIdx];
    final accent = AppTheme.parseHex(activeShoe.accentColor);

    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        child: Stack(
          children: [
            // Chữ nền in hoa khổng lồ phía sau giày
            Positioned(
              left: 0,
              right: 0,
              top: 26,
              child: IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    activeShoe.shortName,
                    key: ValueKey(activeShoe.slug),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.8,
                      color: accent.withValues(alpha: 0.13),
                    ),
                  ),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Text(
                    'THE FULL LINE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                ),

                // Carousel vuốt ngang viewportFraction: 0.82
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: shoes.length,
                    onPageChanged: (index) =>
                        setState(() => _activeIndex = index),
                    itemBuilder: (context, index) {
                      final shoe = shoes[index];
                      final isActive = index == safeIdx;
                      final shoeAccent = AppTheme.parseHex(shoe.accentColor);

                      return GestureDetector(
                        onTap: () => widget.onViewDetails(shoe),
                        child: AnimatedScale(
                          scale: isActive ? 1.0 : 0.84,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: AnimatedOpacity(
                            opacity: isActive ? 1.0 : 0.55,
                            duration: const Duration(milliseconds: 280),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Image.asset(
                                      shoe.imagePath,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.directions_run_rounded,
                                        size: 92,
                                        color:
                                            shoeAccent.withValues(alpha: 0.5),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Đế tròn 2D mềm dưới mỗi đôi giày
                                Container(
                                  width: 210,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: shoeAccent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(99),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.12),
                                        blurRadius: 18,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Dãy chấm chỉ báo trang
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(shoes.length, (i) {
                    final selected = i == safeIdx;
                    return GestureDetector(
                      onTap: () => _jumpTo(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: selected ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: selected
                              ? accent
                              : AppTheme.inkPrimary.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    );
                  }),
                ),

                // Thông tin & nút hành động cho đôi đang xem
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeShoe.name.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.4,
                                      color: AppTheme.inkPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${activeShoe.category} · ${activeShoe.subtitle}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              AppTheme.formatPrice(activeShoe.price),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: const Key('line_details_button'),
                                onPressed: () =>
                                    widget.onViewDetails(activeShoe),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.inkPrimary,
                                  side: const BorderSide(
                                    color: AppTheme.borderColor,
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'View Details',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                key: const Key('line_add_button'),
                                onPressed: () => widget.onQuickAdd(activeShoe),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.inkPrimary,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Add to Bag',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
