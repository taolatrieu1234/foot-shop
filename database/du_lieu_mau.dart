import '../models/danh_muc.dart';
import '../models/giay.dart';
import '../models/meo_hay.dart';

/// Dữ liệu mẫu khởi tạo lần đầu cho `footshop.db`.
///
/// Phân loại 8 đôi giày theo tỷ lệ cân bằng **3 High / 3 Low / 2 Boots**
/// khớp với bộ ảnh đã chuẩn hóa trong `images/footshop/shoes/`.
class FootshopSeedData {
  FootshopSeedData._();

  static const List<CategoryModel> categories = [
    CategoryModel(code: 'High', name: 'Cổ cao', sortOrder: 1),
    CategoryModel(code: 'Low', name: 'Cổ thấp', sortOrder: 2),
    CategoryModel(code: 'Boots', name: 'Bốt', sortOrder: 3),
  ];

  static const List<ShoeModel> shoes = [
    ShoeModel(
      slug: 'oriole',
      name: 'Oriole High-Top',
      shortName: 'ORIOLE',
      tagline: 'SỌC CAM NỔI BẬT.',
      subtitle: 'Thân giày dệt cao cổ, họa tiết sọc hổ.',
      category: 'High',
      price: 13999,
      accentColor: '#FF8F00',
      bgColor: '#FFF3E0',
      imagePath: 'images/footshop/shoes/oriole.png',
      isFeatured: true,
      stock: 18,
    ),
    ShoeModel(
      slug: 'raven',
      name: 'Raven High-Top',
      shortName: 'RAVEN',
      tagline: 'ĐEN TUYỀN CẤT CÁNH.',
      subtitle: 'Da mờ điêu khắc, cổ giày đôi cánh.',
      category: 'High',
      price: 11999,
      accentColor: '#424242',
      bgColor: '#ECECEE',
      imagePath: 'images/footshop/shoes/raven.png',
      isFeatured: true,
      stock: 22,
    ),
    ShoeModel(
      slug: 'cardinal',
      name: 'Cardinal Hi-Top',
      shortName: 'CARDINAL',
      tagline: 'SẮC ĐỎ BỀN BỈ.',
      subtitle: 'Da lộn cổ cao, đế khâu bản rộng.',
      category: 'Boots',
      price: 15999,
      accentColor: '#E91E63',
      bgColor: '#FCE4EC',
      imagePath: 'images/footshop/shoes/cardinal.png',
      boxImagePath: 'images/footshop/boxes/cardinal_box.png',
      isFeatured: true,
      stock: 15,
    ),
    ShoeModel(
      slug: 'magpie',
      name: 'Magpie',
      shortName: 'MAGPIE',
      tagline: 'TƯƠNG PHẢN SẮC NÉT.',
      subtitle: 'Da trắng tinh, mảng cánh xanh chàm.',
      category: 'Low',
      price: 14999,
      accentColor: '#3949AB',
      bgColor: '#E8EAF6',
      imagePath: 'images/footshop/shoes/magpie.png',
      isFeatured: false,
      stock: 20,
    ),
    ShoeModel(
      slug: 'jackdaw',
      name: 'Jackdaw',
      shortName: 'JACKDAW',
      tagline: 'CHẤT ĐƯỜNG PHỐ.',
      subtitle: 'Quai denim wash, da lộn xám than.',
      category: 'Boots',
      price: 12999,
      accentColor: '#1565C0',
      bgColor: '#E3F2FD',
      imagePath: 'images/footshop/shoes/jackdaw.png',
      boxImagePath: 'images/footshop/boxes/jackdaw_box.png',
      isFeatured: false,
      stock: 16,
    ),
    ShoeModel(
      slug: 'starling',
      name: 'Starling High-Top',
      shortName: 'STARLING',
      tagline: 'NHẸ NHÀNG LINH HOẠT.',
      subtitle: 'Dệt knit thoáng khí, cổ tím chấm.',
      category: 'High',
      price: 12999,
      accentColor: '#7E57C2',
      bgColor: '#EDE7F6',
      imagePath: 'images/footshop/shoes/starling.png',
      isFeatured: false,
      stock: 24,
    ),
    ShoeModel(
      slug: 'flamingo',
      name: 'Flamingo',
      shortName: 'FLAMINGO',
      tagline: 'HỒNG ĐẦY CÁ TÍNH.',
      subtitle: 'Thân hồng pastel, cổ gân sọc nổi.',
      category: 'Low',
      price: 13499,
      accentColor: '#F06292',
      bgColor: '#FCE4EC',
      imagePath: 'images/footshop/shoes/flamingo.png',
      isFeatured: true,
      stock: 19,
    ),
    ShoeModel(
      slug: 'macaw',
      name: 'Macaw',
      shortName: 'MACAW',
      tagline: 'SẮC MÀU BẬT TÔNG.',
      subtitle: 'Xanh cobalt rực rỡ, đế sóng neon.',
      category: 'Low',
      price: 14499,
      accentColor: '#00ACC1',
      bgColor: '#E0F7FA',
      imagePath: 'images/footshop/shoes/macaw.png',
      isFeatured: true,
      stock: 14,
    ),
  ];

  /// 3 bài viết chăm sóc giày khớp 3 ảnh mẫu trong `images/footshop/story/`.
  static List<StoryModel> stories(Map<String, int> shoeIdBySlug) {
    return [
      StoryModel(
        title: 'Hãy mua giày vào buổi tối',
        excerpt: 'Bàn chân hơi nở về chiều, thử lúc này chuẩn size nhất.',
        content:
            'Sau một ngày đi lại và đứng nhiều, bàn chân thường nở thêm khoảng nửa size. Thử giày vào buổi sáng có thể thấy vừa thoáng, nhưng đến chiều đi làm về lại dễ bị kích mũi.\n\nHãy thử đôi giày mới vào cuối buổi chiều với đúng đôi tất bạn hay mang hằng ngày. Chừa khoảng một đốt ngón tay trước ngón dài nhất và đi thử vài vòng rồi mới chốt mua.',
        imagePath: 'images/footshop/story/giay1.jpg',
        shoeId: shoeIdBySlug['raven'],
        sortOrder: 1,
      ),
      StoryModel(
        title: 'Vì sao dây giày hay tuột',
        excerpt: 'Nút vuông phẳng giữ chắc suốt cả ngày di chuyển.',
        content:
            'Nhiều người nghĩ do dây giày trơn, nhưng thủ phạm thật sự thường là thắt nhầm nút bà lão thay vì nút vuông. Khi hai tai nơ nằm dọc theo lưỡi gà, mỗi bước chân sẽ làm nút lỏng dần.\n\nHãy đảo ngược chiều vòng thứ hai để nơ nằm ngang phẳng từ lỗ xỏ bên này sang bên kia. Dây vừa gọn đẹp cả ngày vừa vẫn mở ra dễ dàng chỉ với một cái kéo nhẹ.',
        imagePath: 'images/footshop/story/giay2.jpg',
        shoeId: shoeIdBySlug['flamingo'],
        sortOrder: 2,
      ),
      StoryModel(
        title: 'Đôi tất quyết định một nửa',
        excerpt: 'Tất dệt tốt bảo vệ cả gót chân lẫn lót trong giày.',
        content:
            'Một đôi tất mỏng đã dão làm tăng ma sát ngay phía sau cổ giày. Sau vài tháng, lớp lót gót sẽ nhanh sờn rách trước cả khi đế cao su bên ngoài mòn.\n\nHãy chọn tất cotton pha hoặc merino thoáng khí, cao hơn cổ giày một chút. Giày da trắng sạch hơn, gót chân ôm chắc hơn và mỗi bước đi cũng êm nhẹ hơn.',
        imagePath: 'images/footshop/story/giay3.jpg',
        shoeId: shoeIdBySlug['magpie'],
        sortOrder: 3,
      ),
    ];
  }
}
