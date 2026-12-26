/// Model đại diện cho 1 dòng sản phẩm trong giỏ hàng `IN THE BAG` (bảng `cart_items`).
class CartItemModel {
  const CartItemModel({
    this.id,
    required this.shoeId,
    this.size = '41',
    this.quantity = 1,
    required this.addedAt,
    this.shoeName = '',
    this.shortName = '',
    this.category = '',
    this.unitPrice = 0,
    this.imagePath = '',
    this.accentColor = '#141414',
  });

  final int? id;
  final int shoeId;
  final String size;
  final int quantity;
  final DateTime addedAt;

  /// Các trường đọc thêm khi INNER JOIN với bảng `shoes`.
  final String shoeName;
  final String shortName;
  final String category;
  final int unitPrice;
  final String imagePath;
  final String accentColor;

  int get subtotal => unitPrice * quantity;

  factory CartItemModel.fromJoinMap(Map<String, Object?> map) {
    return CartItemModel(
      id: map['id'] as int?,
      shoeId: map['shoe_id'] as int,
      size: map['size'] as String,
      quantity: map['quantity'] as int? ?? 1,
      addedAt: DateTime.parse(map['added_at'] as String),
      shoeName: map['shoe_name'] as String? ?? '',
      shortName: map['short_name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      unitPrice: map['unit_price'] as int? ?? 0,
      imagePath: map['image_path'] as String? ?? '',
      accentColor: map['accent_color'] as String? ?? '#141414',
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'shoe_id': shoeId,
      'size': size,
      'quantity': quantity,
      'added_at': addedAt.toIso8601String(),
    };
  }
}
