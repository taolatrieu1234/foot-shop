import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../theme/app_theme.dart';

/// Màn hình `ROOST` — Hub thương hiệu, liên kết nhanh và đăng ký nhận tin lưu SQLite.
class RoostScreen extends StatefulWidget {
  const RoostScreen({
    super.key,
    required this.onNavigate,
    required this.onSelectBallCategory,
    this.onSubscribeEmail,
  });

  final ValueChanged<FootshopPage> onNavigate;
  final ValueChanged<String> onSelectBallCategory;

  /// Cho phép tiêm hàm giả lập khi chạy widget test.
  final Future<bool> Function(String email)? onSubscribeEmail;

  @override
  State<RoostScreen> createState() => _RoostScreenState();
}

class _RoostScreenState extends State<RoostScreen> {
  static final RegExp _emailRegex =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _emailController = TextEditingController();
  bool _isSubmitting = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final email = _emailController.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      setState(() {
        _statusMessage = 'Please enter a valid email address.';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
    });

    try {
      final subscribe = widget.onSubscribeEmail ??
          FootshopDbHelper.instance.subscribeNewsletter;
      final inserted = await subscribe(email);
      if (!mounted) return;
      setState(() {
        if (inserted) {
          _statusMessage = 'Subscribed! New birds will arrive by post.';
          _statusIsError = false;
          _emailController.clear();
        } else {
          _statusMessage = 'This email is already on the list.';
          _statusIsError = false;
        }
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Khối đăng ký nhận tin
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NEWSLETTER',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: AppTheme.accentCrimson,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'New birds, by post',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Leave your email to save your spot locally in SQLite.',
                      style: TextStyle(color: AppTheme.inkSecondary),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('roost_email_field'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            onSubmitted: (_) => _handleSignUp(),
                            decoration: InputDecoration(
                              hintText: 'you@example.com',
                              filled: true,
                              fillColor: AppTheme.lightBg,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.borderColor,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.borderColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          key: const Key('roost_signup_button'),
                          onPressed: _isSubmitting ? null : _handleSignUp,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.inkPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Sign up',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _statusMessage!,
                        key: const Key('roost_status_text'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _statusIsError
                              ? const Color(0xFFC62828)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Nhóm liên kết nhanh Shop & Explore
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _LinkGroupCard(
                      title: 'Shop',
                      items: const ['High', 'Low', 'Boots'],
                      onTap: widget.onSelectBallCategory,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LinkGroupCard(
                      title: 'Explore',
                      items: const [
                        'Pick',
                        'Look',
                        'Line',
                        'Portraits',
                        'Stories',
                      ],
                      onTap: (label) {
                        final target = FootshopPage.values.firstWhere(
                          (p) => p.label.toLowerCase() == label.toLowerCase(),
                          orElse: () => FootshopPage.pick,
                        );
                        widget.onNavigate(target);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Footer thương hiệu ROOST kèm cụm ảnh tĩnh
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.inkPrimary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final slug in const ['oriole', 'cardinal', 'macaw'])
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: SizedBox(
                                height: 64,
                                child: Image.asset(
                                  'images/footshop/shoes/$slug.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.directions_run_rounded,
                                    color: Colors.white54,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'ROOST',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2.0,
                        height: 0.95,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _scrollToTop,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                      label: const Text('Back to top'),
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

class _LinkGroupCard extends StatelessWidget {
  const _LinkGroupCard({
    required this.title,
    required this.items,
    required this.onTap,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: AppTheme.inkSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in items)
            InkWell(
              onTap: () => onTap(item),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppTheme.inkSecondary,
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
