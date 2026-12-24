/// Model đại diện cho 1 đôi giày trong bảng `shoes`.
class ShoeModel {
  const ShoeModel({
    this.id,
    required this.slug,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.accentColor,
    required this.bgColor,
    required this.imagePath,
    this.boxImagePath,
    this.isFeatured = false,
    this.stock = 20,
  });

  final int? id;
  final String slug;
  final String name;
  final String shortName;
  final String tagline;
  final String subtitle;

  /// Phân loại: `'High'`, `'Low'`, hoặc `'Boots'`.
  final String category;

  final int price;
  final String accentColor;
  final String bgColor;
  final String imagePath;
  final String? boxImagePath;
  final bool isFeatured;
  final int stock;

  /// Đường dẫn tới file mô hình 3D `.glb` tương ứng trong `assets/models/shoes/`.
  String get modelPath => 'assets/models/shoes/$slug.glb';

  factory ShoeModel.fromMap(Map<String, Object?> map) {
    return ShoeModel(
      id: map['id'] as int?,
      slug: map['slug'] as String,
      name: map['name'] as String,
      shortName: map['short_name'] as String,
      tagline: map['tagline'] as String,
      subtitle: map['subtitle'] as String,
      category: map['category'] as String,
      price: map['price'] as int,
      accentColor: map['accent_color'] as String,
      bgColor: map['bg_color'] as String,
      imagePath: map['image_path'] as String,
      boxImagePath: map['box_image_path'] as String?,
      isFeatured: (map['is_featured'] as int? ?? 0) == 1,
      stock: map['stock'] as int? ?? 20,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'slug': slug,
      'name': name,
      'short_name': shortName,
      'tagline': tagline,
      'subtitle': subtitle,
      'category': category,
      'price': price,
      'accent_color': accentColor,
      'bg_color': bgColor,
      'image_path': imagePath,
      'box_image_path': boxImagePath,
      'is_featured': isFeatured ? 1 : 0,
      'stock': stock,
    };
  }

  ShoeModel copyWith({
    int? id,
    String? slug,
    String? name,
    String? shortName,
    String? tagline,
    String? subtitle,
    String? category,
    int? price,
    String? accentColor,
    String? bgColor,
    String? imagePath,
    String? boxImagePath,
    bool? isFeatured,
    int? stock,
  }) {
    return ShoeModel(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      tagline: tagline ?? this.tagline,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      price: price ?? this.price,
      accentColor: accentColor ?? this.accentColor,
      bgColor: bgColor ?? this.bgColor,
      imagePath: imagePath ?? this.imagePath,
      boxImagePath: boxImagePath ?? this.boxImagePath,
      isFeatured: isFeatured ?? this.isFeatured,
      stock: stock ?? this.stock,
    );
  }
}
