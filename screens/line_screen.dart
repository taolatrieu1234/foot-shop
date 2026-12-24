import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';
import '../widgets/line_disc_3d_viewer.dart';
import '../widgets/shoe_3d_viewer.dart';

/// Màn hình `LINE` — Carousel ngang nền trắng tinh giống video gốc (00:14–00:21):
/// - Chữ tên giày condensed khổng lồ chạy parallax kín phía sau đôi giày.
/// - Đĩa bay turntable 3D thật (`line_disc.glb`) tự xoay, nảy khi chọn size / Add to Bag.
/// - Chọn size (`39–43`) trước, bấm `Add to Bag` để đóng hộp 3D & thêm vào giỏ.
class LineScreen extends StatefulWidget {
  const LineScreen({
    super.key,
    required this.onViewDetails,
    required this.onQuickAdd,
    this.onQuickAddWithSize,
    this.initialShoes,
  });

  final ValueChanged<ShoeModel> onViewDetails;
  final ValueChanged<ShoeModel> onQuickAdd;
  final void Function(ShoeModel shoe, String size)? onQuickAddWithSize;

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<ShoeModel>? initialShoes;

  @override
  State<LineScreen> createState() => _LineScreenState();
}

class _LineScreenState extends State<LineScreen> {
  PageController? _pageController;
  bool? _lastIsDesktop;
  Future<List<ShoeModel>>? _shoesFuture;
  int _activeIndex = 0;
  double _pageOffset = 0.0;
  String _selectedSize = '41';
  int _discSwipeToken = 0;
  int _discBounceToken = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialShoes == null) {
      _shoesFuture = FootshopDbHelper.instance.getShoes();
    }
  }

  void _ensureController(bool isDesktop) {
    if (_pageController != null && _lastIsDesktop == isDesktop) return;
    final old = _pageController;
    _lastIsDesktop = isDesktop;
    _pageController = PageController(
      viewportFraction: isDesktop ? 0.36 : 0.50,
      initialPage: _activeIndex,
    )..addListener(() {
        if (_pageController != null &&
            _pageController!.hasClients &&
            _pageController!.page != null) {
          setState(() => _pageOffset = _pageController!.page!);
        }
      });
    old?.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureController(AppTheme.isDesktop(context));
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _jumpTo(int index) {
    _pageController?.animateToPage(
      index,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _addShoeWithSize(ShoeModel shoe, String size) {
    setState(() {
      _selectedSize = size;
      _discBounceToken++;
    });
    if (widget.onQuickAddWithSize != null) {
      widget.onQuickAddWithSize!(shoe, size);
    } else {
      widget.onQuickAdd(shoe);
    }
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
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load collection:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.inkSecondary),
              ),
            ),
          );
        }
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildDotsRow(List<ShoeModel> shoes, int safeIdx, Color accent) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Previous shoe',
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          onPressed: safeIdx > 0 ? () => _jumpTo(safeIdx - 1) : null,
          icon: Icon(
            Icons.chevron_left_rounded,
            size: 20,
            color: safeIdx > 0
                ? AppTheme.inkPrimary
                : AppTheme.inkPrimary.withValues(alpha: 0.22),
          ),
        ),
        ...List.generate(shoes.length, (i) {
          final selected = i == safeIdx;
          return GestureDetector(
            onTap: () => _jumpTo(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: selected ? 14 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: selected
                    ? accent
                    : AppTheme.inkPrimary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          );
        }),
        IconButton(
          tooltip: 'Next shoe',
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          onPressed:
              safeIdx < shoes.length - 1 ? () => _jumpTo(safeIdx + 1) : null,
          icon: Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: safeIdx < shoes.length - 1
                ? AppTheme.inkPrimary
                : AppTheme.inkPrimary.withValues(alpha: 0.22),
          ),
        ),
      ],
    );
  }

  Widget _buildSizeCircles(ShoeModel activeShoe, Color accent) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final size in AppTheme.availableSizes)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: 'Select size $size',
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () => setState(() {
                  _selectedSize = size;
                  _discBounceToken++;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: size == _selectedSize
                        ? AppTheme.inkPrimary
                        : Colors.white,
                    border: Border.all(
                      color: size == _selectedSize
                          ? AppTheme.inkPrimary
                          : AppTheme.inkPrimary.withValues(alpha: 0.24),
                      width: 1.25,
                    ),
                  ),
                  child: Text(
                    size,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: size == _selectedSize
                          ? Colors.white
                          : AppTheme.inkPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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

    final isDesktop = AppTheme.isDesktop(context);
    _ensureController(isDesktop);
    final safeIdx = _activeIndex.clamp(0, shoes.length - 1);
    final activeShoe = shoes[safeIdx];
    final accent = AppTheme.parseHex(activeShoe.accentColor);
    final fractionalShift = (_pageOffset - safeIdx).clamp(-1.0, 1.0);

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Stack(
          children: [
            // Typography khổng lồ condensed đậm phủ gần kín nền trắng giống video (00:14–00:21)
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment(0, isDesktop ? -0.24 : -0.18),
                  child: Transform.translate(
                    offset: Offset(-fractionalShift * 110, 0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: FittedBox(
                        key: ValueKey(activeShoe.slug),
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            activeShoe.shortName,
                            maxLines: 1,
                            style: AppTheme.displayStyle(
                              fontSize: isDesktop ? 240 : 148,
                              color: accent.withValues(alpha: 0.90),
                              letterSpacing: -6.0,
                              height: 0.84,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Carousel ngang + đĩa bay 3D cố định dưới giày trung tâm (1 WebGL context duy nhất!)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stageW = isDesktop ? 310.0 : 236.0;
                      final stageH = isDesktop ? 286.0 : 232.0;
                      // Khung WebGL của đĩa cần đủ cao để model-viewer không thu nhỏ theo chiều dọc
                      final discW = isDesktop ? 370.0 : 276.0;
                      final discH = isDesktop ? 225.0 : 170.0;
                      final centerTop = (constraints.maxHeight - stageH) * 0.5;
                      final discTop = centerTop + stageH - (discH * 0.60);

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Đĩa bay 3D duy nhất nằm ngay dưới đôi giày đang chọn
                          Positioned(
                            top: discTop,
                            child: LineDisc3DViewer(
                              accentColor: accent,
                              width: discW,
                              height: discH,
                              swipeToken: _discSwipeToken,
                              bounceToken: _discBounceToken,
                            ),
                          ),

                          // Carousel ngang (thuần 3D, chỉ 1 đĩa bay 3D chung dưới giày active)
                          PageView.builder(
                            controller: _pageController,
                            clipBehavior: Clip.none,
                            itemCount: shoes.length,
                            onPageChanged: (index) => setState(() {
                              _activeIndex = index;
                              _discSwipeToken++;
                            }),
                            itemBuilder: (context, index) {
                              final shoe = shoes[index];
                              final isActive = index == safeIdx;
                              final shoeAccent =
                                  AppTheme.parseHex(shoe.accentColor);
                              final delta =
                                  (index - _pageOffset).clamp(-2.0, 2.0);
                              final absDelta = delta.abs();
                              final scale = isDesktop
                                  ? (1.0 - absDelta * 0.22).clamp(0.56, 1.0)
                                  : (1.0 - absDelta * 0.36).clamp(0.48, 1.0);
                              final opacity = isDesktop
                                  ? (1.0 - absDelta * 0.34).clamp(0.32, 1.0)
                                  : (1.0 - absDelta * 0.28).clamp(0.45, 1.0);
                              final yShift = isDesktop
                                  ? absDelta * 28.0
                                  : -absDelta * 26.0;

                              return GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () => isActive
                                    ? widget.onViewDetails(shoe)
                                    : _jumpTo(index),
                                child: OverflowBox(
                                  minWidth: 0,
                                  minHeight: 0,
                                  maxWidth: stageW,
                                  maxHeight: stageH + 64,
                                  child: Opacity(
                                    opacity: opacity,
                                    child: Transform.translate(
                                      offset: Offset(0, yShift),
                                      child: Transform.scale(
                                        scale: scale,
                                        child: SizedBox(
                                          height: stageH,
                                          width: stageW,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            clipBehavior: Clip.none,
                                            children: [
                                              // Đôi giày thuần 3D xoay 360° (không vẽ ảnh 2D)
                                              Positioned(
                                                bottom: 22,
                                                child: Shoe3DViewer(
                                                  key: ValueKey(
                                                    'line_3d_${shoe.slug}',
                                                  ),
                                                  modelPath: shoe.modelPath,
                                                  accentColor: shoeAccent,
                                                  width: stageW,
                                                  height: isDesktop ? 255 : 206,
                                                  enableTouch: isActive,
                                                  darkSurface: false,
                                                  showControls: isActive,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // HUD đáy tối giản kiểu video gốc (00:14–00:21)
                if (isDesktop)
                  _buildDesktopHud(shoes, activeShoe, safeIdx, accent)
                else
                  _buildMobileHud(shoes, activeShoe, safeIdx, accent),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopHud(
    List<ShoeModel> shoes,
    ShoeModel activeShoe,
    int safeIdx,
    Color accent,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 0, 36, 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Bên trái: giá + nhắc chọn size + vòng tròn size (chạm là đóng hộp 3D!) + chấm
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Row(
                    key: ValueKey(activeShoe.slug),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        AppTheme.formatPrice(activeShoe.price),
                        style: AppTheme.displayStyle(
                          fontSize: 32,
                          color: AppTheme.inkPrimary,
                          fontStyle: FontStyle.normal,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        activeShoe.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Pick your size, then tap Add to Bag.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _buildSizeCircles(activeShoe, accent),
                const SizedBox(height: 8),
                _buildDotsRow(shoes, safeIdx, accent),
              ],
            ),
          ),

          // Bên phải: tagline + nút Details / Add nhỏ gọn sắc cạnh
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                activeShoe.tagline,
                style: AppTheme.displayStyle(
                  fontSize: 18,
                  color: AppTheme.inkSecondary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    key: const Key('line_details_button'),
                    onPressed: () => widget.onViewDetails(activeShoe),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.inkPrimary,
                      side: const BorderSide(
                        color: AppTheme.inkPrimary,
                        width: 1.3,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    child: const Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('line_add_button'),
                    onPressed: () =>
                        _addShoeWithSize(activeShoe, _selectedSize),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.inkPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    child: const Text(
                      'Add to Bag',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHud(
    List<ShoeModel> shoes,
    ShoeModel activeShoe,
    int safeIdx,
    Color accent,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Column(
                    key: ValueKey(activeShoe.slug),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTheme.formatPrice(activeShoe.price),
                        style: AppTheme.displayStyle(
                          fontSize: 28,
                          color: AppTheme.inkPrimary,
                          fontStyle: FontStyle.normal,
                          letterSpacing: -0.8,
                        ),
                      ),
                      Text(
                        activeShoe.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildDotsRow(shoes, safeIdx, accent),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Pick your size, then tap Add to Bag.',
            style: TextStyle(fontSize: 11.5, color: AppTheme.inkSecondary),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _buildSizeCircles(activeShoe, accent),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('line_details_button'),
                  onPressed: () => widget.onViewDetails(activeShoe),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.inkPrimary,
                    side: const BorderSide(
                      color: AppTheme.inkPrimary,
                      width: 1.4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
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
                  onPressed: () => _addShoeWithSize(activeShoe, _selectedSize),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.inkPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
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
    );
  }
}
