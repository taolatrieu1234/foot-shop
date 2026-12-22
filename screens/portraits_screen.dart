import 'package:flutter/material.dart';

import '../database/footshop_db_helper.dart';
import '../models/portrait_model.dart';
import '../theme/app_theme.dart';
import 'portrait_detail_screen.dart';

/// Màn hình `PORTRAITS` — Thư viện chân dung chim & giày (100% ảnh tĩnh, không video).
class PortraitsScreen extends StatefulWidget {
  const PortraitsScreen({
    super.key,
    required this.onShopShoeId,
    this.initialPortraits,
  });

  final ValueChanged<int> onShopShoeId;

  /// Cho phép truyền dữ liệu giả lập khi chạy widget test.
  final List<PortraitModel>? initialPortraits;

  @override
  State<PortraitsScreen> createState() => _PortraitsScreenState();
}

class _PortraitsScreenState extends State<PortraitsScreen> {
  Future<List<PortraitModel>>? _portraitsFuture;

  @override
  void initState() {
    super.initState();
    if (widget.initialPortraits == null) {
      _portraitsFuture = FootshopDbHelper.instance.getPortraits();
    }
  }

  void _openDetail(PortraitModel portrait) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PortraitDetailScreen(
          portrait: portrait,
          onShopShoeId: widget.onShopShoeId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialPortraits != null) {
      return _buildContent(widget.initialPortraits!);
    }
    return FutureBuilder<List<PortraitModel>>(
      future: _portraitsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildContent(snapshot.data ?? const []);
      },
    );
  }

  Widget _buildContent(List<PortraitModel> portraits) {
    return ColoredBox(
      color: AppTheme.lightBg,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Family portraits',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.9,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Every shoe has a relative. Tap a frame to meet the bird it came from.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _PortraitOvalCard(
                    portrait: portraits[index],
                    onTap: () => _openDetail(portraits[index]),
                  ),
                  childCount: portraits.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortraitOvalCard extends StatelessWidget {
  const _PortraitOvalCard({
    required this.portrait,
    required this.onTap,
  });

  final PortraitModel portrait;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frameColor = AppTheme.parseHex(portrait.frameColor);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Hero(
              tag: 'portrait_${portrait.birdName}',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(120),
                    bottom: Radius.circular(28),
                  ),
                  border: Border.all(color: frameColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: frameColor.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(112),
                    bottom: Radius.circular(22),
                  ),
                  child: Container(
                    color: frameColor.withValues(alpha: 0.12),
                    child: Image.asset(
                      portrait.birdImagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: portrait.shoeImagePath == null
                                  ? Icon(
                                      Icons.photo_outlined,
                                      size: 44,
                                      color: frameColor,
                                    )
                                  : Image.asset(
                                      portrait.shoeImagePath!,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.photo_outlined,
                                        size: 44,
                                        color: frameColor,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'STATIC FRAME',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: frameColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            portrait.birdName.toUpperCase(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: AppTheme.inkPrimary,
            ),
          ),
          Text(
            portrait.shoeName ?? portrait.birdName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
