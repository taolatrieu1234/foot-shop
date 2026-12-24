import 'package:flutter/material.dart';

import '../controllers/cart_controller.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../theme/app_theme.dart';

/// Modal giỏ hàng `IN THE BAG`:
/// - **Desktop (`>= 900px`)**: trượt từ cạnh phải dạng side drawer rộng `400px`, cao 100%,
///   làm mờ nhẹ nền phía sau giống video gốc (00:22–00:23).
/// - **Mobile (`< 900px`)**: BottomSheet cao ~85% màn hình.
class BagBottomSheet extends StatelessWidget {
  const BagBottomSheet({
    super.key,
    required this.cartController,
    this.onBrowseBall,
    this.isDrawer = false,
  });

  final CartController cartController;
  final VoidCallback? onBrowseBall;
  final bool isDrawer;

  static Future<void> show(
    BuildContext context, {
    required CartController cartController,
    VoidCallback? onBrowseBall,
  }) {
    if (AppTheme.isDesktop(context)) {
      return showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Close bag',
        barrierColor: Colors.black.withValues(alpha: 0.42),
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (dialogContext, _, _) => Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: 400,
              height: double.infinity,
              child: BagBottomSheet(
                cartController: cartController,
                onBrowseBall: onBrowseBall,
                isDrawer: true,
              ),
            ),
          ),
        ),
        transitionBuilder: (_, anim, _, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: BagBottomSheet(
          cartController: cartController,
          onBrowseBall: onBrowseBall,
        ),
      ),
    );
  }

  Future<void> _handleCheckout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final rootContext = navigator.context;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final OrderModel order = await cartController.checkout();
      if (!context.mounted) return;
      navigator.pop();
      await showDialog<void>(
        context: rootContext,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppTheme.surfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF2E7D32),
            size: 44,
          ),
          title: const Text(
            'ORDER CONFIRMED',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Order #${order.id}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${order.itemCount} item(s) · ${AppTheme.formatPrice(order.totalAmount)}',
                style: const TextStyle(color: AppTheme.inkSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'Status: ${order.status}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.inkPrimary,
              ),
              child: const Text('DONE'),
            ),
          ],
        ),
      );
    } on StateError catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isDrawer
            ? BorderRadius.zero
            : const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: isDrawer
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 28,
                  offset: const Offset(-6, 0),
                ),
              ]
            : null,
      ),
      child: SafeArea(
        top: isDrawer,
        child: ListenableBuilder(
          listenable: cartController,
          builder: (context, _) {
            final items = cartController.items;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isDrawer) ...[
                  const SizedBox(height: 10),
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
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 12, 14),
                  child: Row(
                    children: [
                      Text(
                        'IN THE BAG',
                        style: AppTheme.displayStyle(
                          fontSize: 28,
                          color: AppTheme.inkPrimary,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.inkPrimary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${cartController.totalItems}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close bag',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: cartController.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? _EmptyBagView(
                              onBrowseBall: () {
                                Navigator.of(context).pop();
                                onBrowseBall?.call();
                              },
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) => _BagItemTile(
                                item: items[index],
                                cartController: cartController,
                              ),
                            ),
                ),
                if (items.isNotEmpty) ...[
                  const Divider(),
                  Container(
                    color: AppTheme.surfaceWhite,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.inkSecondary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              AppTheme.formatPrice(cartController.totalAmount),
                              key: const Key('bag_total_amount'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          key: const Key('bag_checkout_button'),
                          onPressed: cartController.isCheckingOut
                              ? null
                              : () => _handleCheckout(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.inkPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          child: Text(
                            cartController.isCheckingOut
                                ? 'CHECKING OUT...'
                                : 'CHECK OUT',
                            style: AppTheme.displayStyle(
                              fontSize: 16,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'This is a demo shop. Nothing is charged and nothing ships.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyBagView extends StatelessWidget {
  const _EmptyBagView({required this.onBrowseBall});
  final VoidCallback onBrowseBall;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 56,
              color: AppTheme.inkSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your bag is empty.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.inkPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pick a pair from BALL to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.inkSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onBrowseBall,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.inkPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'BROWSE BALL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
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

class _BagItemTile extends StatelessWidget {
  const _BagItemTile({
    required this.item,
    required this.cartController,
  });

  final CartItemModel item;
  final CartController cartController;

  @override
  Widget build(BuildContext context) {
    final itemId = item.id;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 78,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0EE),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Image.asset(
              item.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.directions_run_rounded,
                color: AppTheme.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.shoeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove item',
                      onPressed: itemId == null
                          ? null
                          : () => cartController.removeItem(itemId),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Size ${item.size} · ${AppTheme.formatPrice(item.unitPrice)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Decrease quantity',
                      onTap: itemId == null
                          ? null
                          : () => cartController.updateQuantity(
                                itemId,
                                item.quantity - 1,
                              ),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Increase quantity',
                      onTap: itemId == null
                          ? null
                          : () => cartController.updateQuantity(
                                itemId,
                                item.quantity + 1,
                              ),
                    ),
                    const Spacer(),
                    Text(
                      AppTheme.formatPrice(item.subtotal),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.lightBg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 16, color: AppTheme.inkPrimary),
          ),
        ),
      ),
    );
  }
}
