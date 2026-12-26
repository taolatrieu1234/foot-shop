/// Model đại diện cho 1 danh mục giày trong bảng `categories`.
class CategoryModel {
  const CategoryModel({
    this.id,
    required this.code,
    required this.name,
    this.sortOrder = 0,
  });

  final int? id;

  /// Mã khóa liên kết với cột `shoes.category` (vd: `'High'`, `'Low'`, `'Boots'`).
  final String code;

  /// Tên hiển thị tiếng Việt (vd: `'Cổ cao'`, `'Cổ thấp'`, `'Bốt'`).
  final String name;

  final int sortOrder;

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'sort_order': sortOrder,
    };
  }

  CategoryModel copyWith({
    int? id,
    String? code,
    String? name,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
