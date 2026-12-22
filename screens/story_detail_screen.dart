import 'package:flutter/material.dart';

import '../models/story_model.dart';
import '../theme/app_theme.dart';

/// Màn hình đọc chi tiết bài viết chăm sóc giày kèm nút lật ảnh/chữ (`AnimatedSwitcher`).
class StoryDetailScreen extends StatefulWidget {
  const StoryDetailScreen({
    super.key,
    required this.story,
    this.accentColor = AppTheme.inkPrimary,
  });

  final StoryModel story;
  final Color accentColor;

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  bool _showPhoto = false;

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final paragraphs = story.content
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        backgroundColor: AppTheme.lightBg,
        foregroundColor: AppTheme.inkPrimary,
        title: const Text(
          'SHOEBOX NOTE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _showPhoto
                      ? _PhotoFace(
                          key: const ValueKey('photo_face'),
                          story: story,
                          accentColor: widget.accentColor,
                        )
                      : _TextFace(
                          key: const ValueKey('text_face'),
                          story: story,
                          paragraphs: paragraphs,
                          accentColor: widget.accentColor,
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('story_flip_button'),
                  onPressed: () => setState(() => _showPhoto = !_showPhoto),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.inkPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    _showPhoto
                        ? Icons.article_outlined
                        : Icons.photo_outlined,
                  ),
                  label: Text(
                    _showPhoto ? 'Read the back' : 'See the photo',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextFace extends StatelessWidget {
  const _TextFace({
    super.key,
    required this.story,
    required this.paragraphs,
    required this.accentColor,
  });

  final StoryModel story;
  final List<String> paragraphs;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'NOTE #0${story.sortOrder}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: accentColor,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              story.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                height: 1.12,
                letterSpacing: -0.7,
                color: AppTheme.inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              story.excerpt,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: AppTheme.inkSecondary,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Divider(),
            ),
            for (var i = 0; i < paragraphs.length; i++) ...[
              Text(
                paragraphs[i],
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.65,
                  color: AppTheme.inkPrimary,
                ),
              ),
              if (i < paragraphs.length - 1) const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoFace extends StatelessWidget {
  const _PhotoFace({
    super.key,
    required this.story,
    required this.accentColor,
  });

  final StoryModel story;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                color: accentColor.withValues(alpha: 0.14),
                child: Image.asset(
                  story.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.photo_camera_back_outlined,
                          size: 64,
                          color: accentColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Shoebox photo placeholder',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            story.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
