/// Model đại diện cho chân dung loài chim cảm hứng (bảng `bird_portraits`).
///
/// Chỉ sử dụng ảnh tĩnh (`birdImagePath`), không dùng video.
class PortraitModel {
  const PortraitModel({
    this.id,
    required this.shoeId,
    required this.birdName,
    required this.summary,
    required this.story,
    required this.birdImagePath,
    required this.frameColor,
    this.shoeName,
    this.shoeSlug,
    this.shoeImagePath,
  });

  final int? id;
  final int shoeId;
  final String birdName;
  final String summary;
  final String story;
  final String birdImagePath;
  final String frameColor;

  /// Các trường tùy chọn khi JOIN với bảng `shoes`.
  final String? shoeName;
  final String? shoeSlug;
  final String? shoeImagePath;

  factory PortraitModel.fromMap(Map<String, Object?> map) {
    return PortraitModel(
      id: map['id'] as int?,
      shoeId: map['shoe_id'] as int,
      birdName: map['bird_name'] as String,
      summary: map['summary'] as String,
      story: map['story'] as String,
      birdImagePath: map['bird_image_path'] as String,
      frameColor: map['frame_color'] as String,
    );
  }

  factory PortraitModel.fromJoinMap(Map<String, Object?> map) {
    return PortraitModel(
      id: map['id'] as int?,
      shoeId: map['shoe_id'] as int,
      birdName: map['bird_name'] as String,
      summary: map['summary'] as String,
      story: map['story'] as String,
      birdImagePath: map['bird_image_path'] as String,
      frameColor: map['frame_color'] as String,
      shoeName: map['shoe_name'] as String?,
      shoeSlug: map['shoe_slug'] as String?,
      shoeImagePath: map['shoe_image_path'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'shoe_id': shoeId,
      'bird_name': birdName,
      'summary': summary,
      'story': story,
      'bird_image_path': birdImagePath,
      'frame_color': frameColor,
    };
  }
}
