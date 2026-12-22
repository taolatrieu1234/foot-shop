import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/story_model.dart';
import '../theme/app_theme.dart';
import 'story_detail_screen.dart';

/// Màn hình `STORIES` — "Kept in a shoebox" dạng thẻ ảnh in biên tập.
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

class _StoriesScreenState extends State<StoriesScreen> {
  static const List<Color> _cardAccents = [
    Color(0xFF1565C0),
    Color(0xFFB81D24),
    Color(0xFF37474F),
    Color(0xFF6A1B9A),
  ];

  Future<List<StoryModel>>? _storiesFuture;

  @override
  void initState() {
    super.initState();
    if (widget.initialStories == null) {
      _storiesFuture = FootshopDbHelper.instance.getStories();
    }
  }

  void _openStory(StoryModel story, Color accent) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryDetailScreen(story: story, accentColor: accent),
      ),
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
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildContent(List<StoryModel> stories) {
    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          itemCount: stories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kept in a shoebox',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.9,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Scroll through the photos. Each one comes from the shoebox.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            final story = stories[index - 1];
            final accent = _cardAccents[(index - 1) % _cardAccents.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _StoryEditorialCard(
                story: story,
                accentColor: accent,
                onTap: () => _openStory(story, accent),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StoryEditorialCard extends StatelessWidget {
  const _StoryEditorialCard({
    required this.story,
    required this.accentColor,
    required this.onTap,
  });

  final StoryModel story;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: SizedBox(
                  height: 145,
                  child: Image.asset(
                    story.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accentColor.withValues(alpha: 0.16),
                            accentColor.withValues(alpha: 0.36),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 46,
                              color: accentColor,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                story.excerpt,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                  color: Color.lerp(
                                    accentColor,
                                    Colors.black,
                                    0.35,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        story.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
