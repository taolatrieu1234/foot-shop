import 'package:flutter/material.dart';

import '../database/co_so_du_lieu.dart';
import '../models/danh_muc.dart';
import '../models/giay.dart';
import '../theme/giao_dien_chung.dart';

/// Màn hình `BALL` — Danh sách giày phẳng 2D (`GridView.builder` 2 cột) phong cách
/// studio tối giản giống phân đoạn lưới phẳng trong video (00:30–00:34), không dùng khối cầu 3D.
class BallScreen extends StatefulWidget {
  const BallScreen({
    super.key,
    required this.onSelectShoe,
    required this.onQuickAdd,
    this.initialCategory = 'All',
  });

  final ValueChanged<ShoeModel> onSelectShoe;
  final ValueChanged<ShoeModel> onQuickAdd;
  final String initialCategory;

  @override
  State<BallScreen> createState() => _BallScreenState();
}

class _BallScreenState extends State<BallScreen> {
  static const List<CategoryModel> _fallbackCategories = [
    CategoryModel(code: 'High', name: 'Cổ cao', sortOrder: 1),
    CategoryModel(code: 'Low', name: 'Cổ thấp', sortOrder: 2),
    CategoryModel(code: 'Boots', name: 'Bốt', sortOrder: 3),
  ];

  late final TextEditingController _searchController;
  late String _selectedCategory;
  List<CategoryModel> _categories = _fallbackCategories;
  List<ShoeModel> _shoes = const [];
  bool _isLoading = false;
  int _animGeneration = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedCategory = widget.initialCategory.isEmpty
        ? 'All'
        : widget.initialCategory;
    _loadShoes();
  }

  @override
  void didUpdateWidget(covariant BallScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory) {
      _selectedCategory = widget.initialCategory.isEmpty
          ? 'All'
          : widget.initialCategory;
      _loadShoes();
    }
  }

  String _categoryLabel(String code) {
    if (code == 'All') return 'Tất cả';
    for (final cat in _categories) {
      if (cat.code == code) return cat.name;
    }
    return AppTheme.categoryLabel(code);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadShoes() async {
    final keyword = _searchController.text.trim();

    setState(() => _isLoading = true);
    try {
      final categories = await FootshopDbHelper.instance.getCategories();
      final validCodes = {'All', ...categories.map((c) => c.code)};
      final safeSelected =
          validCodes.contains(_selectedCategory) ? _selectedCategory : 'All';
      final result = await FootshopDbHelper.instance.getShoes(
        keyword: keyword,
        category: safeSelected == 'All' ? null : safeSelected,
      );
      if (!mounted) return;
      setState(() {
        _categories = categories.isEmpty ? _fallbackCategories : categories;
        _selectedCategory = safeSelected;
        _shoes = result;
        _animGeneration++;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    'TẤT CẢ GIÀY',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_shoes.length} đôi',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Thanh tìm kiếm dạng pill tối giản
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                key: const Key('ball_search_field'),
                controller: _searchController,
                onChanged: (_) => _loadShoes(),
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên giày...',
                  hintStyle: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.inkSecondary,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Xóa tìm kiếm',
                          onPressed: () {
                            _searchController.clear();
                            _loadShoes();
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: AppTheme.surfaceWhite,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: const BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: const BorderSide(
                      color: AppTheme.inkPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // Dãy lọc phân loại đọc động từ bảng `categories`
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(
                children: ['All', ..._categories.map((c) => c.code)].map((cat) {
                  final selected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_categoryLabel(cat)),
                      selected: selected,
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                        _loadShoes();
                      },
                      selectedColor: AppTheme.inkPrimary,
                      backgroundColor: AppTheme.surfaceWhite,
                      side: BorderSide(
                        color: selected
                            ? AppTheme.inkPrimary
                            : AppTheme.borderColor,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppTheme.inkPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Lưới giày phẳng 2D kiểu gallery thoáng sạch (00:30-00:34)
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _shoes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 46,
                                color: AppTheme.inkSecondary,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Không có giày phù hợp với bộ lọc.',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _selectedCategory = 'All');
                                  _loadShoes();
                                },
                                child: const Text('Đặt lại bộ lọc'),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 22),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.80,
                          ),
                          itemCount: _shoes.length,
                          itemBuilder: (context, index) => _BallStudioShoeCard(
                            key: ValueKey(
                              'ball_${_animGeneration}_${_shoes[index].slug}',
                            ),
                            shoe: _shoes[index],
                            index: index,
                            categoryLabel: _categoryLabel(_shoes[index].category),
                            onTap: () => widget.onSelectShoe(_shoes[index]),
                            onQuickAdd: () => widget.onQuickAdd(_shoes[index]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BallStudioShoeCard extends StatefulWidget {
  const _BallStudioShoeCard({
    super.key,
    required this.shoe,
    required this.index,
    required this.categoryLabel,
    required this.onTap,
    required this.onQuickAdd,
  });

  final ShoeModel shoe;
  final int index;
  final String categoryLabel;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  State<_BallStudioShoeCard> createState() => _BallStudioShoeCardState();
}

class _BallStudioShoeCardState extends State<_BallStudioShoeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final accent = AppTheme.parseHex(shoe.accentColor);
    final delayMs = (widget.index * 55).clamp(0, 320);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 360 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1.0 - value)),
          child: child,
        ),
      ),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.categoryLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Bóng sàn elip mềm dưới gầm giày giống ảnh studio 00:30
                      Positioned(
                        bottom: 8,
                        child: Container(
                          width: 94,
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Image.asset(
                          shoe.imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.directions_run_rounded,
                            size: 42,
                            color: accent.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  shoe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      AppTheme.formatPrice(shoe.price),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: AppTheme.inkPrimary,
                      borderRadius: BorderRadius.circular(99),
                      child: InkWell(
                        key: Key('ball_add_${shoe.slug}'),
                        onTap: widget.onQuickAdd,
                        borderRadius: BorderRadius.circular(99),
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
