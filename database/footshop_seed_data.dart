import '../models/portrait_model.dart';
import '../models/shoe_model.dart';
import '../models/shoe_part_model.dart';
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

  /// 5 lớp cấu tạo mặc định cho trang `LOOK` (mẫu `Cardinal Hi-Top`).
  static List<ShoePartModel> cardinalParts(int cardinalShoeId) {
    return [
      ShoePartModel(
        shoeId: cardinalShoeId,
        partKey: 'upper',
        partLabel: 'Upper',
        description:
            'Full-grain crimson leather paired with a padded matte-black ankle collar and double-row contrast stitching.',
        layerOrder: 1,
        imagePath: 'images/footshop/parts/cardinal_upper.png',
      ),
      ShoePartModel(
        shoeId: cardinalShoeId,
        partKey: 'footbed',
        partLabel: 'Footbed',
        description:
            'Contoured cork-foam insole that moulds gently to your arch over the first week of daily wear.',
        layerOrder: 2,
        imagePath: 'images/footshop/parts/cardinal_footbed.png',
      ),
      ShoePartModel(
        shoeId: cardinalShoeId,
        partKey: 'sock',
        partLabel: 'Sock',
        description:
            'Breathable brushed micro-mesh liner that keeps the heel locked in without rubbing on long walks.',
        layerOrder: 3,
        imagePath: 'images/footshop/parts/cardinal_sock.png',
      ),
      ShoePartModel(
        shoeId: cardinalShoeId,
        partKey: 'springs',
        partLabel: 'Springs',
        description:
            'Dual-density heel cushioning puck tucked inside the midsole cavity to soften hard pavement landings.',
        layerOrder: 4,
        imagePath: 'images/footshop/parts/cardinal_springs.png',
      ),
      ShoePartModel(
        shoeId: cardinalShoeId,
        partKey: 'sole',
        partLabel: 'Sole',
        description:
            'Sewn flat wide rubber cupsole with a clean welt groove for reliable urban grip and easy wiping.',
        layerOrder: 5,
        imagePath: 'images/footshop/parts/cardinal_sole.png',
      ),
    ];
  }

  /// 4 chân dung loài chim cho trang `PORTRAITS` (chỉ ảnh tĩnh, không video).
  static List<PortraitModel> portraits(Map<String, int> shoeIdBySlug) {
    return [
      PortraitModel(
        shoeId: shoeIdBySlug['flamingo']!,
        birdName: 'Flamingo',
        summary: 'Calm stance, unmistakable pastel pink.',
        story:
            'Inspired by soft lagoon plumage balanced on crisp pale legs, the Flamingo pairs muted bubblegum tones with a clean white cupsole and ribbed ankle stripe.',
        birdImagePath: 'images/footshop/birds/flamingo.png',
        frameColor: '#EC407A',
      ),
      PortraitModel(
        shoeId: shoeIdBySlug['macaw']!,
        birdName: 'Macaw',
        summary: 'Loud cobalt wings with bright neon energy.',
        story:
            'Macaws never blend into the canopy. Neither does this pair: sweeping white diagonal cuts break across royal blue panels above a bold wave-sculpted lime sole.',
        birdImagePath: 'images/footshop/birds/macaw.png',
        frameColor: '#1E88E5',
      ),
      PortraitModel(
        shoeId: shoeIdBySlug['cardinal']!,
        birdName: 'Cardinal',
        summary: 'Steady winter crimson framed in black.',
        story:
            'Built around the sharp crest and jet-black mask of a northern cardinal, this boot anchors deep red leather with contrast white stitches and a grounded flat sole.',
        birdImagePath: 'images/footshop/birds/cardinal.png',
        frameColor: '#D81B60',
      ),
      PortraitModel(
        shoeId: shoeIdBySlug['raven']!,
        birdName: 'Raven',
        summary: 'Sculpted midnight feathers built to glide.',
        story:
            'Every detail stays monochrome matte black so the layered wing panels catch light on their own, turning a classic high-top silhouette into pure shadow in motion.',
        birdImagePath: 'images/footshop/birds/raven.png',
        frameColor: '#424242',
      ),
    ];
  }

  /// 4 bài viết chăm sóc giày cho trang `STORIES` ("Kept in a shoebox").
  static List<StoryModel> stories(Map<String, int> shoeIdBySlug) {
    return [
      StoryModel(
        title: 'Wet shoes want newspaper',
        excerpt: 'Skip the heater — dry leather slowly from the inside out.',
        content:
            'When rain catches you halfway home, pull the laces loose, slip out the insoles, and pack each toe box with crumpled plain newspaper.\n\nSwap the paper once it turns damp after two hours. Warm radiators bake leather dry and crack the grain, while patient air drying keeps the shape crisp for the next morning.',
        imagePath: 'images/footshop/stories/wet_shoes.png',
        shoeId: shoeIdBySlug['jackdaw'],
        sortOrder: 1,
      ),
      StoryModel(
        title: 'Let the mud dry first',
        excerpt: 'Brushing wet dirt only pushes stains deeper into suede.',
        content:
            'The hardest habit to learn after a muddy park walk is doing nothing for a few hours. Wet clay smears right into the nap when wiped early.\n\nOnce dry, it turns chalky and flakes away cleanly with a soft horsehair brush. Follow up with short back-and-forth strokes around the midsole welt to lift the last dust.',
        imagePath: 'images/footshop/stories/dry_mud.png',
        shoeId: shoeIdBySlug['cardinal'],
        sortOrder: 2,
      ),
      StoryModel(
        title: 'A last job for old boots',
        excerpt: 'Retired pairs still earn their keep on messy weekends.',
        content:
            'Every favourite boot eventually reaches the end of its street life. Before tossing a worn pair, demote it to workshop, gardening, or heavy-rain errands.\n\nSaving your newer uppers from paint drips and gravel stretches the life of the whole rotation — and keeps well-broken-in soles useful a little longer.',
        imagePath: 'images/footshop/stories/old_boots.png',
        shoeId: shoeIdBySlug['raven'],
        sortOrder: 3,
      ),
      StoryModel(
        title: 'Socks do half the work',
        excerpt: 'Good knit pairs protect both your heel and the shoe liner.',
        content:
            'A thin worn sock lets friction build up right behind the ankle collar. Over months, that friction shreds heel linings long before the rubber outsole wears flat.\n\nChoose breathable cotton-blend or merino crew socks that rise above the cuff. Your shoes stay fresher, fit steadier, and feel lighter by the end of the day.',
        imagePath: 'images/footshop/stories/socks.png',
        shoeId: shoeIdBySlug['starling'],
        sortOrder: 4,
      ),
    ];
  }
}
