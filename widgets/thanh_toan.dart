import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/quan_ly_gio_hang.dart';
import '../models/don_hang.dart';
import '../theme/giao_dien_chung.dart';

/// Luồng thanh toán cho khách vãng lai (không cần tài khoản):
/// 1. Nhập thông tin nhận hàng (Họ tên, SĐT, Địa chỉ, Ghi chú tùy chọn).
/// 2. Xem thông tin chuyển khoản DEMO + nút Copy, bấm `I'VE TRANSFERRED`.
/// 3. Lưu đơn (`AWAITING_VERIFICATION`) vào DB qua `db.transaction` để Admin đọc sau.
class CheckoutFlow {
  CheckoutFlow._();

  static const _demoBankName = 'NGÂN HÀNG DEMO (Mẫu)';
  static const _demoAccountNumber = '0000 1234 5678';
  static const _demoAccountHolder = 'FOOTSHOP DEMO STORE';
  static const _demoQrPath = 'images/footshop/payment/qr_demo.png';

  static Future<void> start(
    BuildContext context, {
    required CartController cartController,
  }) async {
    final bagNavigator = Navigator.of(context);
    final savedOrder = await showDialog<OrderModel>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _CheckoutDialog(cartController: cartController),
    );
    if (savedOrder != null && bagNavigator.canPop()) {
      bagNavigator.pop();
    }
  }
}

enum _CheckoutStep { form, transfer, done }

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog({required this.cartController});

  final CartController cartController;

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  _CheckoutStep _step = _CheckoutStep.form;
  OrderModel? _savedOrder;
  bool _isSubmitting = false;
  String? _submitError;
  String? _copiedKey;
  Timer? _copyResetTimer;

  String get _memoText {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? 'FOOTSHOP DON HANG' : 'FOOTSHOP $digits';
  }

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (digits.isEmpty) return 'Vui lòng nhập số điện thoại.';
    if (!RegExp(r'^\d{8,15}$').hasMatch(digits)) {
      return 'Nhập số điện thoại hợp lệ (8–15 chữ số).';
    }
    return null;
  }

  void _goToTransfer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitError = null;
      _step = _CheckoutStep.transfer;
    });
  }

  Future<void> _copy(String key, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _copyResetTimer?.cancel();
    setState(() => _copiedKey = key);
    _copyResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedKey = null);
    });
  }

  Future<void> _completeTransfer() async {
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final order = await widget.cartController.checkout(
        customerName: _nameCtrl.text,
        customerPhone: _phoneCtrl.text,
        shippingAddress: _addressCtrl.text,
        note: _noteCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _savedOrder = order;
        _step = _CheckoutStep.done;
      });
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = 'Không thể lưu đơn hàng: $e';
      });
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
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
    final child = switch (_step) {
      _CheckoutStep.form => _buildFormStep(),
      _CheckoutStep.transfer => _buildTransferStep(),
      _CheckoutStep.done => _buildDoneStep(_savedOrder!),
    };

    return Dialog(
      backgroundColor: AppTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: child,
        ),
      ),
    );
  }

  Widget _buildFormStep() {
    final totalItems = widget.cartController.totalItems;
    final totalAmount = widget.cartController.totalAmount;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THÔNG TIN NHẬN HÀNG',
                      style: AppTheme.displayStyle(
                        fontSize: 22,
                        color: AppTheme.inkPrimary,
                        letterSpacing: -0.2,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalItems đôi · ${AppTheme.formatPrice(totalAmount)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Đóng biểu mẫu',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('checkout_name_field'),
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: _fieldDecoration(
              label: 'Họ và tên *',
              hint: 'Nguyễn Văn A',
            ),
            validator: (value) {
              if ((value ?? '').trim().length < 2) {
                return 'Vui lòng nhập họ và tên.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('checkout_phone_field'),
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Số điện thoại *',
              hint: '0901 234 567',
            ),
            validator: _validatePhone,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('checkout_address_field'),
            controller: _addressCtrl,
            minLines: 2,
            maxLines: 3,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Địa chỉ nhận hàng *',
              hint: 'Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành',
            ),
            validator: (value) {
              if ((value ?? '').trim().length < 6) {
                return 'Vui lòng nhập địa chỉ nhận hàng.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('checkout_note_field'),
            controller: _noteCtrl,
            maxLines: 2,
            decoration: _fieldDecoration(
              label: 'Ghi chú giao hàng (tùy chọn)',
              hint: 'Gọi trước khi giao, giao giờ hành chính...',
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.lightBg,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  size: 20,
                  color: AppTheme.inkPrimary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHUYỂN KHOẢN NGÂN HÀNG (DEMO)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Không cần tài khoản. Thông tin chuyển khoản hiện ở bước sau.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('checkout_continue_button'),
            onPressed: _goToTransfer,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.inkPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            child: Text(
              'TIẾP TỤC CHUYỂN KHOẢN',
              style: AppTheme.displayStyle(
                fontSize: 15,
                color: Colors.white,
                letterSpacing: 0.8,
                height: 1.08,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferStep() {
    final totalItems = widget.cartController.totalItems;
    final totalAmount = widget.cartController.totalAmount;
    final formattedAmount = AppTheme.formatPrice(totalAmount);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'CHUYỂN KHOẢN',
          textAlign: TextAlign.center,
          style: AppTheme.displayStyle(
            fontSize: 25,
            color: AppTheme.inkPrimary,
            letterSpacing: -0.3,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$totalItems đôi · $formattedAmount',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.inkSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.lightBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'THÔNG TIN CHUYỂN KHOẢN DEMO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: AppTheme.inkSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        CheckoutFlow._demoQrPath,
                        width: 170,
                        height: 170,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(
                          width: 170,
                          height: 170,
                          child: Center(
                            child: Icon(
                              Icons.qr_code_2_rounded,
                              size: 84,
                              color: AppTheme.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Quét mã QR demo để chuyển khoản',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _CopyRow(
                label: 'Ngân hàng',
                value: CheckoutFlow._demoBankName,
              ),
              const Divider(height: 16),
              _CopyRow(
                label: 'Số tài khoản',
                value: CheckoutFlow._demoAccountNumber,
                copied: _copiedKey == 'account',
                onCopy: () => _copy(
                  'account',
                  CheckoutFlow._demoAccountNumber.replaceAll(' ', ''),
                ),
              ),
              const Divider(height: 16),
              const _CopyRow(
                label: 'Chủ tài khoản',
                value: CheckoutFlow._demoAccountHolder,
              ),
              const Divider(height: 16),
              _CopyRow(
                label: 'Số tiền',
                value: formattedAmount,
                copied: _copiedKey == 'amount',
                onCopy: () => _copy('amount', '$totalAmount'),
              ),
              const Divider(height: 16),
              _CopyRow(
                label: 'Nội dung chuyển khoản',
                value: _memoText,
                highlight: true,
                copied: _copiedKey == 'memo',
                onCopy: () => _copy('memo', _memoText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _RecipientSummary(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          note: _noteCtrl.text.trim(),
        ),
        const SizedBox(height: 10),
        const Text(
          'Màn hình chuyển khoản demo — không có giao dịch thật nào được thực hiện.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: AppTheme.inkSecondary),
        ),
        if (_submitError != null) ...[
          const SizedBox(height: 8),
          Text(
            _submitError!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB3261E),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('transfer_back_button'),
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() => _step = _CheckoutStep.form),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.inkPrimary,
                  side: const BorderSide(color: AppTheme.inkPrimary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: const Text(
                  'QUAY LẠI',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                key: const Key('transfer_confirm_button'),
                onPressed: _isSubmitting ? null : _completeTransfer,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.inkPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child: Text(
                  _isSubmitting ? 'ĐANG LƯU ĐƠN...' : 'TÔI ĐÃ CHUYỂN KHOẢN',
                  style: AppTheme.displayStyle(
                    fontSize: 14,
                    color: Colors.white,
                    letterSpacing: 0.6,
                    height: 1.08,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoneStep(OrderModel order) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF2E7D32),
          size: 48,
        ),
        const SizedBox(height: 10),
        Text(
          'ĐÃ GHI NHẬN ĐƠN HÀNG',
          textAlign: TextAlign.center,
          style: AppTheme.displayStyle(
            fontSize: 23,
            color: AppTheme.inkPrimary,
            letterSpacing: -0.3,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Đơn #${order.id} · ${AppTheme.formatPrice(order.totalAmount)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.inkPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Trạng thái: ${OrderStatus.label(order.status)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2E7D32),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Cảm ơn bạn! Lưu lại mã đơn #${order.id} và số điện thoại để tra cứu trạng thái đơn ở biểu tượng hóa đơn trên thanh menu.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppTheme.inkSecondary),
        ),
        const SizedBox(height: 14),
        _RecipientSummary(
          name: order.customerName,
          phone: order.customerPhone,
          address: order.shippingAddress,
          note: order.note,
        ),
        const SizedBox(height: 18),
        FilledButton(
          key: const Key('transfer_done_button'),
          onPressed: () => Navigator.of(context).pop(order),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.inkPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          child: const Text(
            'HOÀN TẤT',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8),
          ),
        ),
      ],
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.copied = false,
    this.onCopy,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool copied;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.inkSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: highlight ? 16 : 14,
                  fontWeight: FontWeight.w900,
                  color: highlight
                      ? const Color(0xFFD84315)
                      : AppTheme.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        if (onCopy != null)
          TextButton.icon(
            onPressed: onCopy,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor:
                  copied ? const Color(0xFF2E7D32) : AppTheme.inkPrimary,
            ),
            icon: Icon(
              copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 15,
            ),
            label: Text(
              copied ? 'Đã chép' : 'Sao chép',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

class _RecipientSummary extends StatelessWidget {
  const _RecipientSummary({
    required this.name,
    required this.phone,
    required this.address,
    required this.note,
  });

  final String name;
  final String phone;
  final String address;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$name · $phone',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.inkPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            address,
            style: const TextStyle(fontSize: 12, color: AppTheme.inkSecondary),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              'Ghi chú: $note',
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppTheme.inkSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
