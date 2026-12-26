import 'package:flutter/foundation.dart';

import '../database/co_so_du_lieu.dart';
import '../models/mon_gio_hang.dart';
import '../models/don_hang.dart';

/// Quản lý trạng thái giỏ hàng dùng chung toàn app và đồng bộ trực tiếp với SQLite.
///
/// Mỗi thao tác thay đổi dữ liệu đều ghi vào `footshop.db` trước, sau đó tải lại
/// danh sách thực tế từ DB rồi mới gọi `notifyListeners()` để mọi widget (Badge,
/// BagBottomSheet) luôn khớp với dữ liệu lưu cục bộ.
class CartController extends ChangeNotifier {
  final FootshopDbHelper _db = FootshopDbHelper.instance;

  List<CartItemModel> _items = const [];
  bool _isLoading = false;
  bool _isCheckingOut = false;

  List<CartItemModel> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isCheckingOut => _isCheckingOut;
  bool get isEmpty => _items.isEmpty;

  /// Tổng số lượng đôi giày trong giỏ (hiển thị trên Badge).
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Tổng tiền tạm tính của toàn bộ giỏ hàng.
  int get totalAmount => _items.fold(0, (sum, item) => sum + item.subtotal);

  /// Đọc danh sách giỏ hàng hiện tại từ SQLite.
  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _db.getCartItems();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Thêm sản phẩm vào giỏ; trùng `(shoeId, size)` thì SQLite tự cộng dồn.
  Future<void> addItem({
    required int shoeId,
    String size = '41',
    int quantity = 1,
  }) async {
    await _db.addToCart(shoeId: shoeId, size: size, quantity: quantity);
    _items = await _db.getCartItems();
    notifyListeners();
  }

  /// Tăng/giảm số lượng; nếu `<= 0` thì xóa luôn dòng đó.
  Future<void> updateQuantity(int cartItemId, int newQty) async {
    await _db.updateCartQuantity(cartItemId, newQty);
    _items = await _db.getCartItems();
    notifyListeners();
  }

  /// Xóa 1 dòng sản phẩm khỏi giỏ.
  Future<void> removeItem(int cartItemId) async {
    await _db.removeCartItem(cartItemId);
    _items = await _db.getCartItems();
    notifyListeners();
  }

  /// Xóa toàn bộ giỏ hàng.
  Future<void> clearCart() async {
    await _db.clearCart();
    _items = const [];
    notifyListeners();
  }

  /// Đặt hàng nguyên tử qua `db.transaction` sau khi khách hoàn tất chuyển khoản demo.
  Future<OrderModel> checkout({
    required String customerName,
    required String customerPhone,
    required String shippingAddress,
    String note = '',
  }) async {
    _isCheckingOut = true;
    notifyListeners();
    try {
      final order = await _db.checkout(
        customerName: customerName,
        customerPhone: customerPhone,
        shippingAddress: shippingAddress,
        note: note,
      );
      _items = const [];
      return order;
    } finally {
      _isCheckingOut = false;
      notifyListeners();
    }
  }
}
