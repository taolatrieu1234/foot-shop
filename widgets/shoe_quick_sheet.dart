import 'package:flutter/material.dart';

import '../controllers/cart_controller.dart';
import '../models/shoe_model.dart';
import '../theme/app_theme.dart';

/// BottomSheet xem nhanh sản phẩm, chọn size (`39`–`43`) và bấm `ADD TO BAG`.
class ShoeQuickSheet extends StatefulWidget {
  const ShoeQuickSheet({
    super.key,
    required this.shoe,
    required this.cartController,
    this.onOpenBag,
  });

  final ShoeModel shoe;
  final CartController cartController;
  final VoidCallback? onOpenBag;

  static Future<void> show(
    BuildContext context, {
    required ShoeModel shoe,
    required CartController cartController,
    VoidCallback? onOpenBag,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ShoeQuickSheet(
        shoe: shoe,
        cartController: cartController,
        onOpenBag: onOpenBag,
      ),
    );
  }

  @override
  State<ShoeQuickSheet> createState() => _ShoeQuickSheetState();
}

class _ShoeQuickSheetState extends State<ShoeQuickSheet> {
  String _selectedSize = '41';
  bool _isAdding = false;

  Future<void> _handleAddToBag() async {
    final shoeId = widget.shoe.id;
    if (shoeId == null || _isAdding) return;

    setState(() => _isAdding = true);
    try {
      await widget.cartController.addItem(
        shoeId: shoeId,
        size: _selectedSize,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.inkPrimary,
            content: Text(
              'Added ${widget.shoe.name} (Size $_selectedSize) to bag.',
            ),
            action: widget.onOpenBag == null
                ? null
                : SnackBarAction(
                    label: 'VIEW BAG',
                    textColor: Colors.amberAccent,
                    onPressed: widget.onOpenBag!,
                  ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final bgTint = AppTheme.parseHex(shoe.bgColor, fallback: AppTheme.lightBg);
    final accent = AppTheme.parseHex(shoe.accentColor);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    shoe.category.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: accent,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: bgTint,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.all(14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Bóng elip mềm vẽ bằng Flutter dưới đế giày
                  Positioned(
                    bottom: 20,
                    child: Container(
                      width: 175,
                      height: 16,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Image.asset(
                    shoe.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                      color: accent.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shoe.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shoe.tagline,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppTheme.formatPrice(shoe.price),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              shoe.subtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.inkSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'SELECT SIZE (EU)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppTheme.inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppTheme.availableSizes.map((size) {
                final selected = size == _selectedSize;
                return ChoiceChip(
                  label: Text(size),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedSize = size),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppTheme.inkPrimary,
                  ),
                  selectedColor: AppTheme.inkPrimary,
                  backgroundColor: AppTheme.lightBg,
                  side: BorderSide(
                    color: selected ? AppTheme.inkPrimary : AppTheme.borderColor,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('quick_sheet_add_button'),
              onPressed: _isAdding ? null : _handleAddToBag,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.inkPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _isAdding ? 'ADDING...' : 'ADD TO BAG — SIZE $_selectedSize',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
