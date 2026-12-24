import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/story_model.dart';
import '../theme/app_theme.dart';
import '../widgets/footshop_motion.dart';

/// Màn hình `STORIES` — Thẻ ghi chú mẹo chăm sóc giày:
/// - Nền trắng tinh, tiêu đề `Shoe notes` ghim góc trên trái.
/// - Khi mới mở, xấp thẻ ảnh polaroid trồi nhẹ từ dưới lên.
/// - Carousel ngang hiển thị 1 thẻ ảnh nghiêng lớn (các thẻ kế bên ló góc mờ sau),
///   dải tiêu đề màu đậm cắt ngang mép dưới ảnh.
/// - Chạm vào thẻ hoặc bấm `Read the back` sẽ **lật thẻ 3D tại chỗ** (`rotationY`)
///   sang mặt sau nền pastel (2 cột chữ trên Desktop, 1 cột trên Mobile).
class StoriesScreen extends StatefulWidget {
  const StoriesScreen({
    super.key,
    this.initialStories,
  });

  /// Cho phép truyền danh sách giả lập khi chạy widget test.
  final List<StoryModel>? initialStories;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen>
    with TickerProviderStateMixin {
  static const List<Color> _cardAccents = [
    Color(0xFFD84315),
    Color(0xFFE91E63),
    Color(0xFF1565C0),
  ];

  late final PageController _pageController;
  late final AnimationController _enterController;
  late final AnimationController _flipController;
  Future<List<StoryModel>>? _storiesFuture;
  int _activeIndex = 0;
  double _pageOffset = 0.0;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.86)
      ..addListener(() {
        if (_pageController.hasClients && _pageController.page != null) {
          setState(() => _pageOffset = _pageController.page!);
        }
      });
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: isFootshopTestEnv ? 1.0 : 0.0,
    );
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    if (!isFootshopTestEnv) {
      _enterController.forward();
    }
    if (widget.initialStories == null) {
      _storiesFuture = FootshopDbHelper.instance.getStories();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _enterController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    setState(() => _isFlipped = !_isFlipped);
    if (_isFlipped) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  void _resetFlipIfNeeded() {
    if (!_isFlipped) return;
    setState(() => _isFlipped = false);
    _flipController.reverse();
  }

  void _jumpTo(int index, int count) {
    final target = index.clamp(0, count - 1);
    _resetFlipIfNeeded();
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialStories != null) {
      return _buildContent(widget.initialStories!);
    }
    return FutureBuilder<List<StoryModel>>(
      future: _storiesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load stories:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.inkSecondary),
              ),
            ),
          );
        }
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildContent(List<StoryModel> stories) {
    if (stories.isEmpty) {
      return const Center(
        child: Text(
          'No stories found.',
          style: TextStyle(color: AppTheme.inkSecondary),
        ),
      );
    }

    final isDesktop = AppTheme.isDesktop(context);
    final safeIdx = _activeIndex.clamp(0, stories.length - 1);
    final activeAccent = _cardAccents[safeIdx % _cardAccents.length];

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header gọn đầu trang
            Padding(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 40 : 20,
                isDesktop ? 16 : 12,
                isDesktop ? 40 : 20,
                6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shoe notes',
                    style: AppTheme.displayStyle(
                      fontSize: isDesktop ? 40 : 30,
                      color: AppTheme.inkPrimary,
                      letterSpacing: -1.0,
                      height: 0.96,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Swipe through real tips. Flip any card to read the note behind it.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Carousel polaroid trồi từ hộp + lật 3D tại chỗ
            Expanded(
              child: AnimatedBuilder(
                animation: _enterController,
                builder: (context, child) {
                  final e = Curves.easeOutBack.transform(
                    _enterController.value.clamp(0.0, 1.0),
                  );
                  return Transform.translate(
                    offset: Offset(0, 72.0 * (1.0 - e)),
                    child: Opacity(
                      opacity: _enterController.value.clamp(0.0, 1.0),
                      child: child,
                    ),
                  );
                },
                child: PageView.builder(
                  controller: _pageController,
                  clipBehavior: Clip.none,
                  itemCount: stories.length,
                  physics: _isFlipped
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _activeIndex = index);
                    _resetFlipIfNeeded();
                  },
                  itemBuilder: (context, index) {
                    final story = stories[index];
                    final accent = _cardAccents[index % _cardAccents.length];
                    final isActive = index == safeIdx;
                    final delta = (index - _pageOffset).clamp(-1.0, 1.0);
                    final absDelta = delta.abs();
                    final baseTilt = index.isEven ? -0.028 : 0.028;
                    final tilt = isActive && _isFlipped
                        ? 0.0
                        : baseTilt + (delta * 0.045);
                    final scale = (1.0 - absDelta * 0.14).clamp(0.82, 1.0);
                    final opacity = (1.0 - absDelta * 0.36).clamp(0.42, 1.0);

                    return Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isDesktop ? 760 : 420,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 24 : 8,
                            vertical: isDesktop ? 16 : 12,
                          ),
                          child: Opacity(
                            opacity: opacity,
                            child: Transform.scale(
                              scale: scale,
                              child: Transform.rotate(
                                angle: tilt,
                                child: isActive
                                    ? _FlippableStoryCard(
                                        story: story,
                                        accentColor: accent,
                                        isDesktop: isDesktop,
                                        flipAnimation: _flipController,
                                        onToggleFlip: _toggleFlip,
                                      )
                                    : GestureDetector(
                                        onTap: () =>
                                            _jumpTo(index, stories.length),
                                        child: _StoryPhotoFace(
                                          story: story,
                                          accentColor: accent,
                                          isDesktop: isDesktop,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Thanh điều khiển đáy giống video gốc (00:45–00:50)
            Padding(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 40 : 20,
                4,
                isDesktop ? 40 : 20,
                18,
              ),
              child: Row(
                children: [
                  // Mũi tên + chấm chỉ báo bên trái
                  IconButton(
                    tooltip: 'Previous story',
                    visualDensity: VisualDensity.compact,
                    onPressed: safeIdx > 0
                        ? () => _jumpTo(safeIdx - 1, stories.length)
                        : null,
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: safeIdx > 0
                          ? AppTheme.inkPrimary
                          : AppTheme.inkPrimary.withValues(alpha: 0.24),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(stories.length, (i) {
                      final selected = i == safeIdx;
                      final dotAccent = _cardAccents[i % _cardAccents.length];
                      return GestureDetector(
                        onTap: () => _jumpTo(i, stories.length),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: selected ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: selected
                                ? dotAccent
                                : AppTheme.inkPrimary.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      );
                    }),
                  ),
                  IconButton(
                    tooltip: 'Next story',
                    visualDensity: VisualDensity.compact,
                    onPressed: safeIdx < stories.length - 1
                        ? () => _jumpTo(safeIdx + 1, stories.length)
                        : null,
                    icon: Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: safeIdx < stories.length - 1
                          ? AppTheme.inkPrimary
                          : AppTheme.inkPrimary.withValues(alpha: 0.24),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    key: const Key('story_flip_button'),
                    onPressed: _toggleFlip,
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          _isFlipped ? activeAccent : AppTheme.inkPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    icon: Icon(
                      _isFlipped
                          ? Icons.photo_outlined
                          : Icons.article_outlined,
                      size: 16,
                    ),
                    label: Text(
                      _isFlipped ? 'See the photo' : 'Read the back',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlippableStoryCard extends StatelessWidget {
  const _FlippableStoryCard({
    required this.story,
    required this.accentColor,
    required this.isDesktop,
    required this.flipAnimation,
    required this.onToggleFlip,
  });

  final StoryModel story;
  final Color accentColor;
  final bool isDesktop;
  final Animation<double> flipAnimation;
  final VoidCallback onToggleFlip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggleFlip,
      child: AnimatedBuilder(
        animation: flipAnimation,
        builder: (context, _) {
          final angle =
              Curves.easeInOutCubic.transform(flipAnimation.value) * math.pi;
          final showFront = angle <= (math.pi / 2);

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateY(angle),
            child: showFront
                ? _StoryPhotoFace(
                    story: story,
                    accentColor: accentColor,
                    isDesktop: isDesktop,
                  )
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _StoryTextFace(
                      story: story,
                      accentColor: accentColor,
                      isDesktop: isDesktop,
                      onClose: onToggleFlip,
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _StoryPhotoFace extends StatelessWidget {
  const _StoryPhotoFace({
    required this.story,
    required this.accentColor,
    required this.isDesktop,
  });

  final StoryModel story;
  final Color accentColor;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final cardH = isDesktop ? 410.0 : 370.0;

    return Container(
      height: cardH,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              story.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: accentColor.withValues(alpha: 0.18),
                alignment: Alignment.center,
                child: Icon(
                  Icons.photo_library_outlined,
                  size: 56,
                  color: accentColor,
                ),
              ),
            ),
          ),
          // Dải tiêu đề màu đậm cắt ngang mép dưới ảnh giống video gốc (00:45–00:47)
          Positioned(
            left: -4,
            right: -4,
            bottom: 18,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 22 : 16,
                vertical: isDesktop ? 14 : 11,
              ),
              decoration: BoxDecoration(
                color: accentColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.displayStyle(
                        fontSize: isDesktop ? 30 : 22,
                        color: Colors.white,
                        fontStyle: FontStyle.normal,
                        letterSpacing: -0.6,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.flip_to_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryTextFace extends StatelessWidget {
  const _StoryTextFace({
    required this.story,
    required this.accentColor,
    required this.isDesktop,
    required this.onClose,
  });

  final StoryModel story;
  final Color accentColor;
  final bool isDesktop;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pastelBg = Color.lerp(accentColor, Colors.white, 0.85)!;
    final paragraphs = story.content
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Container(
      height: isDesktop ? 410.0 : 370.0,
      padding: EdgeInsets.all(isDesktop ? 30 : 22),
      decoration: BoxDecoration(
        color: pastelBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(right: 28),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NOTE #0${story.sortOrder}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.4,
                                  color: accentColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                story.title,
                                style: AppTheme.displayStyle(
                                  fontSize: 38,
                                  color: AppTheme.inkPrimary,
                                  fontStyle: FontStyle.normal,
                                  letterSpacing: -1.0,
                                  height: 0.98,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                story.excerpt,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.45,
                                  color: Color.lerp(
                                    accentColor,
                                    Colors.black,
                                    0.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 26),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < paragraphs.length; i++) ...[
                                  Text(
                                    paragraphs[i],
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.65,
                                      color: AppTheme.inkPrimary,
                                    ),
                                  ),
                                  if (i < paragraphs.length - 1)
                                    const SizedBox(height: 14),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOTE #0${story.sortOrder}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          story.title,
                          style: AppTheme.displayStyle(
                            fontSize: 26,
                            color: AppTheme.inkPrimary,
                            fontStyle: FontStyle.normal,
                            letterSpacing: -0.7,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          story.excerpt,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color.lerp(accentColor, Colors.black, 0.35),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        for (var i = 0; i < paragraphs.length; i++) ...[
                          Text(
                            paragraphs[i],
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                          if (i < paragraphs.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ),
          // Nút đóng X góc trên phải giống video (00:48–00:49)
          Positioned(
            top: -4,
            right: -4,
            child: Material(
              color: AppTheme.inkPrimary,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onClose,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
