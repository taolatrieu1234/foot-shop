import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/shoe_model.dart';
import '../models/shoe_part_model.dart';
import '../theme/app_theme.dart';

/// Màn hình `LOOK` — Phân tách 5 lớp cấu tạo giày 2D bằng `Stack` + `AnimatedPositioned`.
///
/// Khi chưa có ảnh tách lớp thật trong `images/footshop/parts/`, giao diện tự vẽ
/// các lớp minh họa 2D gọn đẹp để vẫn demo đầy đủ hiệu ứng tách/gộp lớp.
class LookScreen extends StatefulWidget {
  const LookScreen({
    super.key,
    required this.onAddToBag,
    this.initialShoe,
    this.initialParts,
  });

  final ValueChanged<ShoeModel> onAddToBag;

  /// Cho phép truyền dữ liệu giả lập khi chạy widget test.
  final ShoeModel? initialShoe;
  final List<ShoePartModel>? initialParts;

  @override
  State<LookScreen> createState() => _LookScreenState();
}

class _LookScreenState extends State<LookScreen> {
  Future<_LookData>? _dataFuture;
  int _selectedIndex = 0;
  bool _isExploded = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialShoe == null || widget.initialParts == null) {
      _dataFuture = _loadData();
    }
  }

  Future<_LookData> _loadData() async {
    final db = FootshopDbHelper.instance;
    final shoe = await db.getShoeBySlug('cardinal');
    if (shoe == null) return const _LookData(shoe: null, parts: []);
    final parts = await db.getShoeParts(shoe.id!);
    return _LookData(shoe: shoe, parts: parts);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialShoe != null && widget.initialParts != null) {
      return _buildContent(
        _LookData(shoe: widget.initialShoe, parts: widget.initialParts!),
      );
    }
    return FutureBuilder<_LookData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildContent(
          snapshot.data ?? const _LookData(shoe: null, parts: []),
        );
      },
    );
  }

  Widget _buildContent(_LookData data) {
    final shoe = data.shoe;
    final parts = data.parts;
    if (shoe == null || parts.isEmpty) {
      return const Center(
        child: Text(
          'No layer data found for Cardinal.',
          style: TextStyle(color: AppTheme.inkSecondary),
        ),
      );
    }

    final accent = AppTheme.parseHex(shoe.accentColor);
    final safeIdx = _selectedIndex.clamp(0, parts.length - 1);
    final selectedPart = parts[safeIdx];

    return ColoredBox(
      color: AppTheme.lookBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tiêu đề + nút ADD TO BAG
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shoe.shortName,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                            height: 1,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'The ${shoe.shortName[0]}${shoe.shortName.substring(1).toLowerCase()}. ${shoe.subtitle}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    key: const Key('look_add_to_bag_button'),
                    onPressed: () => widget.onAddToBag(shoe),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.inkPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ADD TO BAG',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Thanh trạng thái tách lớp & ảnh thu nhỏ mẫu thật
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 36,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.parseHex(
                        shoe.bgColor,
                        fallback: AppTheme.surfaceWhite,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      shoe.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.layers_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '5 layers · ${AppTheme.formatPrice(shoe.price)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    key: const Key('look_toggle_explode_button'),
                    onPressed: () => setState(() => _isExploded = !_isExploded),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.inkPrimary,
                      side: const BorderSide(color: AppTheme.borderColor),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: Icon(
                      _isExploded
                          ? Icons.unfold_less_rounded
                          : Icons.unfold_more_rounded,
                      size: 16,
                    ),
                    label: Text(
                      _isExploded ? 'Stack' : 'Explode',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Khu vực trực quan tách 5 lớp 2D
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final layerHeight = 52.0;
                  final maxSpread =
                      (constraints.maxHeight - layerHeight - 24).clamp(
                    60.0,
                    240.0,
                  );
                  final step = _isExploded
                      ? maxSpread / (parts.length - 1)
                      : 18.0;
                  final totalStackHeight =
                      step * (parts.length - 1) + layerHeight;
                  final startTop =
                      ((constraints.maxHeight - totalStackHeight) / 2)
                          .clamp(8.0, double.infinity);

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < parts.length; i++)
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 360),
                          curve: Curves.easeOutCubic,
                          top: startTop + (i * step),
                          left: i == safeIdx ? 22 : 34,
                          right: i == safeIdx ? 22 : 34,
                          height: layerHeight,
                          child: _ShoeLayerTile(
                            part: parts[i],
                            accent: accent,
                            isSelected: i == safeIdx,
                            onTap: () => setState(() => _selectedIndex = i),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            // Dãy tab chọn từng lớp cấu tạo
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: List.generate(parts.length, (i) {
                  final part = parts[i];
                  final selected = i == safeIdx;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(part.partLabel),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedIndex = i),
                      selectedColor: accent,
                      backgroundColor: AppTheme.surfaceWhite,
                      side: BorderSide(
                        color: selected ? accent : AppTheme.borderColor,
                      ),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppTheme.inkPrimary,
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Hộp mô tả chi tiết lớp đang chọn
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Container(
                  key: ValueKey(selectedPart.partKey),
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'LAYER ${selectedPart.layerOrder} OF ${parts.length}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: accent,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            selectedPart.partLabel.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedPart.description,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LookData {
  const _LookData({required this.shoe, required this.parts});
  final ShoeModel? shoe;
  final List<ShoePartModel> parts;
}

class _ShoeLayerTile extends StatelessWidget {
  const _ShoeLayerTile({
    required this.part,
    required this.accent,
    required this.isSelected,
    required this.onTap,
  });

  final ShoePartModel part;
  final Color accent;
  final bool isSelected;
  final VoidCallback onTap;

  Color _layerFill(String key) {
    return switch (key) {
      'upper' => const Color(0xFFB81D24),
      'footbed' => const Color(0xFFD7B892),
      'sock' => const Color(0xFF455A64),
      'springs' => const Color(0xFFE91E63),
      'sole' => const Color(0xFFE8E6DF),
      _ => AppTheme.surfaceWhite,
    };
  }

  IconData _layerIcon(String key) {
    return switch (key) {
      'upper' => Icons.checkroom_outlined,
      'footbed' => Icons.airline_seat_legroom_extra_rounded,
      'sock' => Icons.texture_rounded,
      'springs' => Icons.waves_rounded,
      'sole' => Icons.horizontal_rule_rounded,
      _ => Icons.layers_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final fill = _layerFill(part.partKey);
    final isLightFill = fill.computeLuminance() > 0.55;
    final fg = isLightFill ? AppTheme.inkPrimary : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 0.96,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: isSelected ? 1.0 : 0.72,
          duration: const Duration(milliseconds: 240),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? accent : Colors.black12,
                width: isSelected ? 2.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? accent : Colors.black)
                      .withValues(alpha: isSelected ? 0.28 : 0.10),
                  blurRadius: isSelected ? 18 : 8,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 34,
                  height: 34,
                  child: Image.asset(
                    part.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      _layerIcon(part.partKey),
                      color: fg,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  part.partLabel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: fg,
                  ),
                ),
                const Spacer(),
                Text(
                  '0${part.layerOrder}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: fg.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
