import '../models/shoe_model.dart';
import '../models/story_model.dart';

/// Dữ liệu mẫu khởi tạo lần đầu cho `footshop.db`.
///
/// Phân loại 8 đôi giày theo tỷ lệ cân bằng **3 High / 3 Low / 2 Boots**
/// khớp với bộ ảnh đã chuẩn hóa trong `images/footshop/shoes/`.
class FootshopSeedData {
  FootshopSeedData._();

  static const List<ShoeModel> shoes = [
    ShoeModel(
      slug: 'oriole',
      name: 'Oriole High-Top',
      shortName: 'ORIOLE',
      tagline: 'STRIPES BITE BACK.',
      subtitle: 'Woven high-top, tiger-stripe shell.',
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
      tagline: 'BLACK TAKES OFF.',
      subtitle: 'Sculpted matte leather, winged collar.',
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
      tagline: 'RED DIGS IN.',
      subtitle: 'Stacked, suede, sewn wide-sole.',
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
      tagline: 'SHARP CONTRAST.',
      subtitle: 'Crisp white leather, indigo wing slash.',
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
      tagline: 'BUILT FOR STREETS.',
      subtitle: 'Washed denim strap, charcoal suede.',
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
      tagline: 'LIGHT ON THE MOVE.',
      subtitle: 'Engineered knit, speckled violet collar.',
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
      tagline: 'PINK HITS HARD.',
      subtitle: 'Pastel pink upper, ribbed stripe collar.',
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
      tagline: 'COLOUR TALKS BACK.',
      subtitle: 'Cobalt blue upper, neon wave sole.',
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
        title: 'Buy shoes in the evening',
        excerpt: 'Feet swell slightly by dusk, giving you the truest fit.',
        content:
            'Your feet widen by half a size after a full day of walking and standing. Morning try-ons can feel roomy in the store, then pinch across the toe box by evening commute.\n\nTry new pairs late in the afternoon with the exact socks you wear daily. Leave a thumb of breathing room past your longest toe and walk a few quick turns before lacing them up for good.',
        imagePath: 'images/footshop/story/giay1.jpg',
        shoeId: shoeIdBySlug['raven'],
        sortOrder: 1,
      ),
      StoryModel(
        title: 'Why your laces come undone',
        excerpt: 'A flat square knot holds pace long after the warm-up.',
        content:
            'Most runners blame slippery laces, yet the real culprit is tying a granny knot instead of a square knot. When loops sit vertically across the tongue, every heel strike whips them looser.\n\nReverse the direction of your second twist so the bow rests flat horizontally from eyelet to eyelet. It stays neat all day and still releases in one clean tug.',
        imagePath: 'images/footshop/story/giay2.jpg',
        shoeId: shoeIdBySlug['flamingo'],
        sortOrder: 2,
      ),
      StoryModel(
        title: 'Socks do half the work',
        excerpt: 'Good knit pairs protect both your heel and the shoe liner.',
        content:
            'A thin worn sock lets friction build up right behind the ankle collar. Over months, that friction shreds heel linings long before the rubber outsole wears flat.\n\nChoose breathable cotton-blend or merino crew socks that rise cleanly above the cuff. Your white leather stays fresher, your heel locks steadier, and every step feels lighter.',
        imagePath: 'images/footshop/story/giay3.jpg',
        shoeId: shoeIdBySlug['magpie'],
        sortOrder: 3,
      ),
    ];
  }
}
