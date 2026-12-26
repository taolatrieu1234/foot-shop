import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/co_so_du_lieu.dart';
import '../models/danh_muc.dart';
import '../models/don_hang.dart';
import '../models/giay.dart';
import '../theme/giao_dien_chung.dart';

/// Màn hình quản trị Admin tối giản:
/// - Tab 1: **Giày** (thêm, sửa, xóa mẫu giày).
/// - Tab 2: **Danh mục** (thêm, sửa, xóa danh mục giày).
/// - Tab 3: **Đơn hàng** (xem thông tin khách/món, xác nhận hoặc hủy đơn).
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _db = FootshopDbHelper.instance;

  List<ShoeModel> _shoes = const [];
  List<CategoryModel> _categories = const [];
  List<OrderModel> _orders = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _db.getShoes(),
        _db.getCategories(),
        _db.getOrders(),
      ]);
      if (!mounted) return;
      setState(() {
        _shoes = results[0] as List<ShoeModel>;
        _categories = results[1] as List<CategoryModel>;
        _orders = results[2] as List<OrderModel>;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              isError ? const Color(0xFFB3261E) : AppTheme.inkPrimary,
          content: Text(message),
        ),
      );
  }

  String _categoryNameOf(String code) {
    for (final cat in _categories) {
      if (cat.code == code) return cat.name;
    }
    return AppTheme.categoryLabel(code);
  }

  int _shoeCountFor(String code) {
    return _shoes.where((s) => s.category == code).length;
  }

  // ---------------------------------------------------------------------------
  // CRUD GIÀY
  // ---------------------------------------------------------------------------

  Future<void> _openShoeForm({ShoeModel? existing}) async {
    if (_categories.isEmpty) {
      _showMessage(
        'Vui lòng tạo ít nhất 1 danh mục trước khi thêm giày.',
        isError: true,
      );
      return;
    }

    final saved = await showDialog<ShoeModel>(
      context: context,
      builder: (_) => _ShoeFormDialog(
        existing: existing,
        categories: _categories,
      ),
    );
    if (saved == null) return;

    try {
      if (existing == null) {
        await _db.insertShoe(saved);
      } else {
        await _db.updateShoe(saved);
      }
      await _loadData();
      _showMessage(
        existing == null
            ? 'Đã thêm giày "${saved.name}".'
            : 'Đã cập nhật "${saved.name}".',
      );
    } on StateError catch (e) {
      _showMessage(e.message, isError: true);
    } catch (e) {
      _showMessage('Lỗi lưu giày: $e', isError: true);
    }
  }

  Future<void> _confirmDeleteShoe(ShoeModel shoe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        title: const Text(
          'Xóa mẫu giày?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Bạn có chắc muốn xóa "${shoe.name}" không? Sản phẩm liên quan trong giỏ hàng cũng sẽ bị gỡ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const Key('admin_confirm_delete_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      if (shoe.id != null) {
        await _db.deleteShoe(shoe.id!);
        await _loadData();
      }
      _showMessage('Đã xóa "${shoe.name}".');
    } catch (e) {
      _showMessage('Không thể xóa giày: $e', isError: true);
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD DANH MỤC
  // ---------------------------------------------------------------------------

  Future<void> _openCategoryForm({CategoryModel? existing}) async {
    final saved = await showDialog<CategoryModel>(
      context: context,
      builder: (_) => _CategoryFormDialog(
        existing: existing,
        suggestedOrder: _categories.length + 1,
      ),
    );
    if (saved == null) return;

    try {
      if (existing == null) {
        await _db.insertCategory(saved);
      } else {
        await _db.updateCategory(saved);
      }
      await _loadData();
      _showMessage(
        existing == null
            ? 'Đã thêm danh mục "${saved.name}".'
            : 'Đã cập nhật "${saved.name}".',
      );
    } on StateError catch (e) {
      _showMessage(e.message, isError: true);
    } catch (e) {
      _showMessage('Lỗi lưu danh mục: $e', isError: true);
    }
  }

  Future<void> _confirmDeleteCategory(CategoryModel cat) async {
    final usedCount = _shoeCountFor(cat.code);
    if (usedCount > 0) {
      _showMessage(
        'Không thể xóa vì còn $usedCount đôi giày thuộc danh mục "${cat.name}".',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        title: const Text(
          'Xóa danh mục?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text('Bạn có chắc muốn xóa danh mục "${cat.name}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            key: const Key('admin_confirm_delete_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      if (cat.id != null) {
        await _db.deleteCategory(cat.id!);
        await _loadData();
      }
      _showMessage('Đã xóa danh mục "${cat.name}".');
    } on StateError catch (e) {
      _showMessage(e.message, isError: true);
    } catch (e) {
      _showMessage('Không thể xóa danh mục: $e', isError: true);
    }
  }

  // ---------------------------------------------------------------------------
  // ĐƠN HÀNG
  // ---------------------------------------------------------------------------

  Future<void> _setOrderStatus(OrderModel order, String newStatus) async {
    final orderId = order.id;
    if (orderId == null) return;
    try {
      await _db.updateOrderStatus(orderId, newStatus);
      await _loadData();
      _showMessage('Đơn #$orderId → ${OrderStatus.label(newStatus)}.');
    } catch (e) {
      _showMessage('Không thể cập nhật đơn hàng: $e', isError: true);
    }
  }

  String _formatOrderDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final tabIdx = _tabController.index;
    final onShoesTab = tabIdx == 0;
    final onOrdersTab = tabIdx == 2;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.inkPrimary,
        leading: IconButton(
          tooltip: 'Về cửa hàng',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'QUẢN TRỊ FOOTSHOP',
          style: AppTheme.displayStyle(
            fontSize: 22,
            color: AppTheme.inkPrimary,
            letterSpacing: -0.2,
            height: 1.08,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Tải lại dữ liệu',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Đăng xuất Admin',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.inkPrimary,
          unselectedLabelColor: AppTheme.inkSecondary,
          indicatorColor: AppTheme.inkPrimary,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
          tabs: [
            Tab(text: 'Giày (${_shoes.length})'),
            Tab(text: 'Danh mục (${_categories.length})'),
            Tab(text: 'Đơn hàng (${_orders.length})'),
          ],
        ),
      ),
      floatingActionButton: onOrdersTab
          ? null
          : FloatingActionButton.extended(
              key: const Key('admin_fab_add'),
              backgroundColor: AppTheme.inkPrimary,
              foregroundColor: Colors.white,
              onPressed: () =>
                  onShoesTab ? _openShoeForm() : _openCategoryForm(),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                onShoesTab ? 'Thêm giày' : 'Thêm danh mục',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildShoesTab(),
                _buildCategoriesTab(),
                _buildOrdersTab(),
              ],
            ),
    );
  }

  Widget _buildShoesTab() {
    if (_shoes.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có mẫu giày nào. Bấm "Thêm giày" để bắt đầu.',
          style: TextStyle(color: AppTheme.inkSecondary),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
          itemCount: _shoes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final shoe = _shoes[index];
            final accent = AppTheme.parseHex(shoe.accentColor);
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.parseHex(
                        shoe.bgColor,
                        fallback: AppTheme.lightBg,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Image.asset(
                      shoe.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.directions_run_rounded,
                        color: accent,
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
                            Flexible(
                              child: Text(
                                shoe.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                            ),
                            if (shoe.isFeatured) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Text(
                                  'Nổi bật',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFE65100),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_categoryNameOf(shoe.category)} · ${AppTheme.formatPrice(shoe.price)} · Kho: ${shoe.stock}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('admin_edit_shoe_${shoe.slug}'),
                    tooltip: 'Sửa giày',
                    onPressed: () => _openShoeForm(existing: shoe),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    key: Key('admin_delete_shoe_${shoe.slug}'),
                    tooltip: 'Xóa giày',
                    color: const Color(0xFFB3261E),
                    onPressed: () => _confirmDeleteShoe(shoe),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoriesTab() {
    if (_categories.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có danh mục nào. Bấm "Thêm danh mục" để bắt đầu.',
          style: TextStyle(color: AppTheme.inkSecondary),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
          itemCount: _categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final count = _shoeCountFor(cat.code);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.lightBg,
                    child: Text(
                      '${cat.sortOrder}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Mã: ${cat.code} · $count đôi giày',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('admin_edit_cat_${cat.code}'),
                    tooltip: 'Sửa danh mục',
                    onPressed: () => _openCategoryForm(existing: cat),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    key: Key('admin_delete_cat_${cat.code}'),
                    tooltip: 'Xóa danh mục',
                    color: count > 0
                        ? AppTheme.inkSecondary.withValues(alpha: 0.45)
                        : const Color(0xFFB3261E),
                    onPressed: () => _confirmDeleteCategory(cat),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    if (_orders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Chưa có đơn hàng nào.',
            style: TextStyle(color: AppTheme.inkSecondary),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = _orders[index];
            final isPending = order.status == OrderStatus.awaitingVerification;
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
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
                              _formatOrderDate(order.createdAt),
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
                  if (order.customerName.isNotEmpty ||
                      order.customerPhone.isNotEmpty)
                    Text(
                      'Khách: ${order.customerName} · ${order.customerPhone}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  if (order.shippingAddress.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Địa chỉ: ${order.shippingAddress}',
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
                        fontSize: 12.5,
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
                        color: AppTheme.lightBg,
                        borderRadius: BorderRadius.circular(6),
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
                      Expanded(
                        child: Text(
                          'Tổng (${order.itemCount} đôi): ${AppTheme.formatPrice(order.totalAmount)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                      ),
                      if (isPending) ...[
                        OutlinedButton(
                          key: Key('admin_cancel_order_${order.id}'),
                          onPressed: () =>
                              _setOrderStatus(order, OrderStatus.cancelled),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFB3261E),
                            side: const BorderSide(color: Color(0xFFB3261E)),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Hủy'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          key: Key('admin_confirm_order_${order.id}'),
                          onPressed: () =>
                              _setOrderStatus(order, OrderStatus.confirmed),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Xác nhận'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShoeFormDialog extends StatefulWidget {
  const _ShoeFormDialog({
    this.existing,
    required this.categories,
  });

  final ShoeModel? existing;
  final List<CategoryModel> categories;

  @override
  State<_ShoeFormDialog> createState() => _ShoeFormDialogState();
}

class _ShoeFormDialogState extends State<_ShoeFormDialog> {
  static const List<String> _imagePresets = [
    'images/footshop/shoes/oriole.png',
    'images/footshop/shoes/raven.png',
    'images/footshop/shoes/cardinal.png',
    'images/footshop/shoes/magpie.png',
    'images/footshop/shoes/jackdaw.png',
    'images/footshop/shoes/starling.png',
    'images/footshop/shoes/flamingo.png',
    'images/footshop/shoes/macaw.png',
  ];

  static const List<String> _accentPresets = [
    '#FF8F00',
    '#424242',
    '#E91E63',
    '#3949AB',
    '#1565C0',
    '#7E57C2',
    '#F06292',
    '#00ACC1',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _shortNameCtrl;
  late final TextEditingController _slugCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;

  late String _categoryCode;
  late String _imagePath;
  late String _accentColor;
  late bool _isFeatured;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _shortNameCtrl = TextEditingController(text: e?.shortName ?? '');
    _slugCtrl = TextEditingController(text: e?.slug ?? '');
    _taglineCtrl = TextEditingController(text: e?.tagline ?? '');
    _subtitleCtrl = TextEditingController(text: e?.subtitle ?? '');
    _priceCtrl = TextEditingController(text: e != null ? '${e.price}' : '12999');
    _stockCtrl = TextEditingController(text: e != null ? '${e.stock}' : '20');

    final validCodes = widget.categories.map((c) => c.code).toSet();
    _categoryCode = (e != null && validCodes.contains(e.category))
        ? e.category
        : widget.categories.first.code;
    _imagePath = (e != null && _imagePresets.contains(e.imagePath))
        ? e.imagePath
        : _imagePresets.first;
    _accentColor = (e != null && _accentPresets.contains(e.accentColor))
        ? e.accentColor
        : _accentPresets.first;
    _isFeatured = e?.isFeatured ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shortNameCtrl.dispose();
    _slugCtrl.dispose();
    _taglineCtrl.dispose();
    _subtitleCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  String _autoSlug(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameCtrl.text.trim();
    final shortName = _shortNameCtrl.text.trim().isEmpty
        ? name.split(' ').first.toUpperCase()
        : _shortNameCtrl.text.trim().toUpperCase();
    final rawSlug = _slugCtrl.text.trim();
    final slug = rawSlug.isEmpty ? _autoSlug(name) : _autoSlug(rawSlug);
    if (slug.isEmpty) return;

    final accent = _accentColor;
    final bgHex = widget.existing?.bgColor ??
        '#${Color.lerp(AppTheme.parseHex(accent), Colors.white, 0.88)!.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

    final model = ShoeModel(
      id: widget.existing?.id,
      slug: slug,
      name: name,
      shortName: shortName,
      tagline: _taglineCtrl.text.trim().isEmpty
          ? 'THIẾT KẾ MỚI.'
          : _taglineCtrl.text.trim().toUpperCase(),
      subtitle: _subtitleCtrl.text.trim().isEmpty
          ? 'Mẫu giày mới cập nhật từ Admin.'
          : _subtitleCtrl.text.trim(),
      category: _categoryCode,
      price: int.parse(_priceCtrl.text.trim()),
      accentColor: accent,
      bgColor: bgHex,
      imagePath: _imagePath,
      boxImagePath: widget.existing?.boxImagePath,
      isFeatured: _isFeatured,
      stock: int.parse(_stockCtrl.text.trim()),
    );
    Navigator.of(context).pop(model);
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppTheme.lightBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Dialog(
      backgroundColor: AppTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'SỬA MẪU GIÀY' : 'THÊM MẪU GIÀY',
                  style: AppTheme.displayStyle(
                    fontSize: 22,
                    color: AppTheme.inkPrimary,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('admin_shoe_name_field'),
                  controller: _nameCtrl,
                  decoration: _decoration('Tên giày *'),
                  onChanged: (v) {
                    if (!isEdit && _slugCtrl.text.isEmpty) {
                      setState(() {});
                    }
                  },
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Vui lòng nhập tên giày.'
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('admin_shoe_slug_field'),
                        controller: _slugCtrl,
                        decoration: _decoration('Slug (vd: falcon-pro)'),
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          final candidate =
                              raw.isEmpty ? _autoSlug(_nameCtrl.text) : _autoSlug(raw);
                          return candidate.isEmpty
                              ? 'Slug không hợp lệ.'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _shortNameCtrl,
                        decoration: _decoration('Tên ngắn (in hoa)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _categoryCode,
                  decoration: _decoration('Danh mục *'),
                  items: widget.categories
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat.code,
                          child: Text(cat.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _categoryCode = val);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('admin_shoe_price_field'),
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _decoration('Giá *'),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n <= 0) ? 'Giá > 0' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _decoration('Tồn kho *'),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n < 0) ? 'Kho >= 0' : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _taglineCtrl,
                  decoration: _decoration('Khẩu hiệu ngắn'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _subtitleCtrl,
                  decoration: _decoration('Mô tả ngắn'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _imagePath,
                  decoration: _decoration('Ảnh mẫu có sẵn'),
                  items: _imagePresets
                      .map(
                        (path) => DropdownMenuItem(
                          value: path,
                          child: Text(path.split('/').last),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _imagePath = val);
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Màu nhấn',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _accentPresets.map((hex) {
                    final selected = hex == _accentColor;
                    final color = AppTheme.parseHex(hex);
                    return GestureDetector(
                      onTap: () => setState(() => _accentColor = hex),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(color: AppTheme.inkPrimary, width: 2.5)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Hiển thị ở trang NỔI BẬT',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  value: _isFeatured,
                  onChanged: (v) => setState(() => _isFeatured = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        key: const Key('admin_save_shoe_button'),
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.inkPrimary,
                        ),
                        child: Text(isEdit ? 'Lưu thay đổi' : 'Thêm giày'),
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

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({
    this.existing,
    required this.suggestedOrder,
  });

  final CategoryModel? existing;
  final int suggestedOrder;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _orderCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _codeCtrl = TextEditingController(text: e?.code ?? '');
    _orderCtrl = TextEditingController(
      text: e != null ? '${e.sortOrder}' : '${widget.suggestedOrder}',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _orderCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final model = CategoryModel(
      id: widget.existing?.id,
      code: widget.existing?.code ?? _codeCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      sortOrder: int.tryParse(_orderCtrl.text.trim()) ?? widget.suggestedOrder,
    );
    Navigator.of(context).pop(model);
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppTheme.lightBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Dialog(
      backgroundColor: AppTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'SỬA DANH MỤC' : 'THÊM DANH MỤC',
                  style: AppTheme.displayStyle(
                    fontSize: 22,
                    color: AppTheme.inkPrimary,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('admin_cat_name_field'),
                  controller: _nameCtrl,
                  decoration: _decoration('Tên danh mục * (vd: Chạy bộ)'),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Vui lòng nhập tên danh mục.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const Key('admin_cat_code_field'),
                  controller: _codeCtrl,
                  enabled: !isEdit,
                  decoration: _decoration('Mã danh mục * (vd: Running)'),
                  validator: (v) {
                    if (isEdit) return null;
                    final code = (v ?? '').trim();
                    if (code.isEmpty) return 'Vui lòng nhập mã danh mục.';
                    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(code)) {
                      return 'Chỉ dùng chữ không dấu, số, _ hoặc -.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _orderCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _decoration('Thứ tự hiển thị'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        key: const Key('admin_save_cat_button'),
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.inkPrimary,
                        ),
                        child: Text(isEdit ? 'Lưu thay đổi' : 'Thêm danh mục'),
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
