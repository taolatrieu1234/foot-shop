/// Model đại diện cho 1 lớp cấu tạo giày ở màn hình `LOOK` (bảng `shoe_parts`).
class ShoePartModel {
  const ShoePartModel({
    this.id,
    required this.shoeId,
    required this.partKey,
    required this.partLabel,
    required this.description,
    required this.layerOrder,
    required this.imagePath,
  });

  final int? id;
  final int shoeId;

  /// `'upper' | 'footbed' | 'sock' | 'springs' | 'sole'`
  final String partKey;

  final String partLabel;
  final String description;

  /// Thứ tự lớp xếp chồng từ trên xuống dưới (1 -> 5).
  final int layerOrder;

  final String imagePath;

  factory ShoePartModel.fromMap(Map<String, Object?> map) {
    return ShoePartModel(
      id: map['id'] as int?,
      shoeId: map['shoe_id'] as int,
      partKey: map['part_key'] as String,
      partLabel: map['part_label'] as String,
      description: map['description'] as String,
      layerOrder: map['layer_order'] as int,
      imagePath: map['image_path'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'shoe_id': shoeId,
      'part_key': partKey,
      'part_label': partLabel,
      'description': description,
      'layer_order': layerOrder,
      'image_path': imagePath,
    };
  }
}
