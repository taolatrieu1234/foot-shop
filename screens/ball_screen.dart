import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';

/// Màn hình `BALL` — Danh sách giày phẳng 2D (`GridView.builder` 2 cột).
///
/// Đã đơn giản hóa từ khối cầu 3D sang lưới sản phẩm phẳng dễ thao tác, tích hợp
/// tìm kiếm SQL parameterized (`LIKE ?`) và lọc nhanh theo `High` / `Low` / `Boots`.
class BallScreen extends StatefulWidget {
  const BallScreen({
    super.key,
    required this.onSelectShoe,
    required this.onQuickAdd,
    this.initialCategory = 'All',
    this.initialShoes,
  });

  final ValueChanged<ShoeModel> onSelectShoe;
  final ValueChanged<ShoeModel> onQuickAdd;
  final String initialCategory;

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<ShoeModel>? initialShoes;

  @override
  State<BallScreen> createState() => _BallScreenState();
}

class _BallScreenState extends State<BallScreen> {
  static const List<String> _categories = ['All', 'High', 'Low', 'Boots'];

  late final TextEditingController _searchController;
  late String _selectedCategory;
  List<ShoeModel> _shoes = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedCategory = _categories.contains(widget.initialCategory)
        ? widget.initialCategory
        : 'All';
    _loadShoes();
  }

  @override
  void didUpdateWidget(covariant BallScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory &&
        _categories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory;
      _loadShoes();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadShoes() async {
    final keyword = _searchController.text.trim();
    final category = _selectedCategory == 'All' ? null : _selectedCategory;

    if (widget.initialShoes != null) {
      final q = keyword.toLowerCase();
      final filtered = widget.initialShoes!.where((shoe) {
        final matchCat = category == null || shoe.category == category;
        final matchKeyword = q.isEmpty ||
            shoe.name.toLowerCase().contains(q) ||
            shoe.shortName.toLowerCase().contains(q) ||
            shoe.subtitle.toLowerCase().contains(q);
        return matchCat && matchKeyword;
      }).toList();
      setState(() => _shoes = filtered);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await FootshopDbHelper.instance.getShoes(
        keyword: keyword,
        category: category,
      );
      if (!mounted) return;
      setState(() => _shoes = result);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'ALL BIRDS',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_shoes.length} ${_shoes.length == 1 ? 'pair' : 'pairs'}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Thanh tìm kiếm theo tên giày / loài chim
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                key: const Key('ball_search_field'),
                controller: _searchController,
                onChanged: (_) => _loadShoes(),
                decoration: InputDecoration(
                  hintText: 'Search shoes or birds...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            _loadShoes();
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: AppTheme.surfaceWhite,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppTheme.inkPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // Thanh lọc phân loại (All / High / Low / Boots)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: _categories.map((cat) {
                  final selected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat == 'All' ? 'All' : cat),
                      selected: selected,
                      showCheckmark: false,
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
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppTheme.inkPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Lưới sản phẩm phẳng 2 cột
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
                                size: 48,
                                color: AppTheme.inkSecondary,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'No shoes match your filter.',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _selectedCategory = 'All');
                                  _loadShoes();
                                },
                                child: const Text('Reset filters'),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: _shoes.length,
                          itemBuilder: (context, index) => _BallShoeCard(
                            shoe: _shoes[index],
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

class _BallShoeCard extends StatelessWidget {
  const _BallShoeCard({
    required this.shoe,
    required this.onTap,
    required this.onQuickAdd,
  });

  final ShoeModel shoe;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final bgTint = AppTheme.parseHex(shoe.bgColor, fallback: AppTheme.lightBg);
    final accent = AppTheme.parseHex(shoe.accentColor);

    return Material(
      color: AppTheme.surfaceWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: bgTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            shoe.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Image.asset(
                            shoe.imagePath,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.directions_run_rounded,
                              size: 40,
                              color: accent.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                shoe.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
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
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: Key('ball_add_${shoe.slug}'),
                      onTap: onQuickAdd,
                      borderRadius: BorderRadius.circular(10),
                      child: const SizedBox(
                        width: 30,
                        height: 30,
                        child: Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 18,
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
    );
  }
}
