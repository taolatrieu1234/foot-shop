/// Model đại diện cho 1 dòng chi tiết trong đơn hàng (bảng `order_items`).
class OrderItemModel {
  const OrderItemModel({
    this.id,
    this.orderId,
    required this.shoeId,
    required this.shoeName,
    required this.size,
    required this.unitPrice,
    required this.quantity,
  });

  final int? id;
  final int? orderId;
  final int shoeId;
  final String shoeName;
  final String size;
  final int unitPrice;
  final int quantity;

  int get subtotal => unitPrice * quantity;

  factory OrderItemModel.fromMap(Map<String, Object?> map) {
    return OrderItemModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int?,
      shoeId: map['shoe_id'] as int,
      shoeName: map['shoe_name'] as String,
      size: map['size'] as String,
      unitPrice: map['unit_price'] as int,
      quantity: map['quantity'] as int,
    );
  }

  Map<String, Object?> toMap({int? overrideOrderId}) {
    return {
      if (id != null) 'id': id,
      'order_id': overrideOrderId ?? orderId,
      'shoe_id': shoeId,
      'shoe_name': shoeName,
      'size': size,
      'unit_price': unitPrice,
      'quantity': quantity,
    };
  }
}

/// Trạng thái xử lý đơn hàng lưu trong cột `orders.status`.
class OrderStatus {
  OrderStatus._();

  static const String awaitingVerification = 'AWAITING_VERIFICATION';
  static const String confirmed = 'CONFIRMED';
  static const String cancelled = 'CANCELLED';

  static String label(String status) {
    return switch (status) {
      awaitingVerification => 'Chờ xác nhận chuyển khoản',
      confirmed => 'Đã xác nhận',
      cancelled => 'Đã hủy',
      _ => status,
    };
  }
}

/// Model đại diện cho 1 đơn hàng đã đặt (bảng `orders`).
class OrderModel {
  const OrderModel({
    this.id,
    required this.totalAmount,
    required this.itemCount,
    this.customerName = '',
    this.customerPhone = '',
    this.shippingAddress = '',
    this.note = '',
    this.paymentMethod = 'BANK_TRANSFER',
    this.status = OrderStatus.awaitingVerification,
    required this.createdAt,
    this.items = const [],
  });

  final int? id;
  final int totalAmount;
  final int itemCount;
  final String customerName;
  final String customerPhone;
  final String shippingAddress;
  final String note;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  /// Nội dung chuyển khoản gợi ý gắn với mã đơn hàng.
  String get transferMemo => id == null ? 'FOOTSHOP' : 'FOOTSHOP #$id';

  factory OrderModel.fromMap(
    Map<String, Object?> map, {
    List<OrderItemModel> items = const [],
  }) {
    return OrderModel(
      id: map['id'] as int?,
      totalAmount: map['total_amount'] as int,
      itemCount: map['item_count'] as int,
      customerName: map['customer_name'] as String? ?? '',
      customerPhone: map['customer_phone'] as String? ?? '',
      shippingAddress: map['shipping_address'] as String? ?? '',
      note: map['note'] as String? ?? '',
      paymentMethod: map['payment_method'] as String? ?? 'BANK_TRANSFER',
      status: map['status'] as String? ?? OrderStatus.awaitingVerification,
      createdAt: DateTime.parse(map['created_at'] as String),
      items: items,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'total_amount': totalAmount,
      'item_count': itemCount,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'shipping_address': shippingAddress,
      'note': note,
      'payment_method': paymentMethod,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
