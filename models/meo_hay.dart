/// Model đại diện cho bài viết chăm sóc giày ở màn hình `STORIES` (bảng `stories`).
class StoryModel {
  const StoryModel({
    this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.imagePath,
    this.shoeId,
    this.sortOrder = 0,
  });

  final int? id;
  final String title;
  final String excerpt;
  final String content;
  final String imagePath;
  final int? shoeId;
  final int sortOrder;

  factory StoryModel.fromMap(Map<String, Object?> map) {
    return StoryModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      excerpt: map['excerpt'] as String,
      content: map['content'] as String,
      imagePath: map['image_path'] as String,
      shoeId: map['shoe_id'] as int?,
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'excerpt': excerpt,
      'content': content,
      'image_path': imagePath,
      'shoe_id': shoeId,
      'sort_order': sortOrder,
    };
  }
}
