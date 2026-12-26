import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/co_so_du_lieu.dart';
import '../models/don_hang.dart';
import '../theme/giao_dien_chung.dart';

/// Hộp thoại tra cứu đơn hàng dành cho khách vãng lai (không cần tài khoản):
/// bắt buộc nhập **cả Mã đơn VÀ Số điện thoại** (`id = ? AND customer_phone = ?`)
/// để vừa tiện xem lại trạng thái đơn, vừa tránh lộ thông tin khách khác.
class OrderLookupDialog extends StatefulWidget {
  const OrderLookupDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const OrderLookupDialog(),
    );
  }

  @override
  State<OrderLookupDialog> createState() => _OrderLookupDialogState();
}

class _OrderLookupDialogState extends State<OrderLookupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _orderIdCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _isSearching = false;
  OrderModel? _foundOrder;
  String? _notFoundMessage;

  @override
  void dispose() {
    _orderIdCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final orderId = int.parse(_orderIdCtrl.text.trim());
    final phone = _phoneCtrl.text.trim();

    setState(() {
      _isSearching = true;
      _foundOrder = null;
      _notFoundMessage = null;
    });

    try {
      final order = await FootshopDbHelper.instance.lookupOrder(
        orderId: orderId,
        customerPhone: phone,
      );
      if (!mounted) return;
      setState(() {
        _foundOrder = order;
        if (order == null) {
          _notFoundMessage =
              'Không tìm thấy đơn #$orderId khớp với số điện thoại này.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _notFoundMessage = 'Không thể tra cứu đơn hàng: $e');
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  InputDecoration _decoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppTheme.lightBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppTheme.inkPrimary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: AppTheme.inkPrimary,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'TRA CỨU ĐƠN HÀNG',
                        style: AppTheme.displayStyle(
                          fontSize: 22,
                          color: AppTheme.inkPrimary,
                          letterSpacing: -0.2,
                          height: 1.08,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Nhập mã đơn hàng và số điện thoại đặt mua để xem trạng thái đơn.',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.inkSecondary),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _orderIdCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Mã đơn hàng *', 'Ví dụ: 1'),
                  validator: (v) {
                    final id = int.tryParse((v ?? '').trim());
                    return (id == null || id <= 0)
                        ? 'Vui lòng nhập mã đơn hàng hợp lệ.'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.search,
                  onFieldSubmitted: (_) => _search(),
                  decoration: _decoration('Số điện thoại đặt hàng *', '0901 234 567'),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.isEmpty) return 'Vui lòng nhập số điện thoại.';
                    if (digits.length < 8 || digits.length > 15) {
                      return 'Nhập số điện thoại hợp lệ (8–15 chữ số).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _isSearching ? null : _search,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.inkPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  child: Text(
                    _isSearching ? 'ĐANG TÌM...' : 'TRA CỨU ĐƠN HÀNG',
                    style: AppTheme.displayStyle(
                      fontSize: 15,
                      color: Colors.white,
                      letterSpacing: 0.8,
                      height: 1.08,
                    ),
                  ),
                ),
                if (_notFoundMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _notFoundMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                  ),
                ],
                if (_foundOrder != null) ...[
                  const SizedBox(height: 16),
                  _buildOrderCard(_foundOrder!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final (badgeBg, badgeFg) = switch (order.status) {
      OrderStatus.confirmed => (
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
        ),
      OrderStatus.cancelled => (
          const Color(0xFFFFEBEE),
          const Color(0xFFB3261E),
        ),
      _ => (
          const Color(0xFFFFF4E5),
          const Color(0xFFE65100),
        ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.lightBg,
        borderRadius: BorderRadius.circular(6),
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
                      'Đơn #${order.id}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    Text(
                      _formatDate(order.createdAt),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  OrderStatus.label(order.status),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          Text(
            '${order.customerName} · ${order.customerPhone}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.inkPrimary,
            ),
          ),
          if (order.shippingAddress.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              order.shippingAddress,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.inkSecondary,
              ),
            ),
          ],
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              'Ghi chú: ${order.note}',
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppTheme.inkSecondary,
              ),
            ),
          ],
          if (order.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}× ${item.shoeName} (Size ${item.size})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.inkPrimary,
                              ),
                            ),
                          ),
                          Text(
                            AppTheme.formatPrice(item.subtotal),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Tổng cộng',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '${order.itemCount} đôi · ${AppTheme.formatPrice(order.totalAmount)}',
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
    );
  }
}
