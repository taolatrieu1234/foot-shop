import 'package:flutter/material.dart';

import '../models/portrait_model.dart';
import '../theme/app_theme.dart';

/// Màn hình chi tiết 1 loài chim & đôi giày tương ứng (chỉ ảnh tĩnh, không video).
class PortraitDetailScreen extends StatelessWidget {
  const PortraitDetailScreen({
    super.key,
    required this.portrait,
    required this.onShopShoeId,
  });

  final PortraitModel portrait;
  final ValueChanged<int> onShopShoeId;

  @override
  Widget build(BuildContext context) {
    final frameColor = AppTheme.parseHex(portrait.frameColor);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ảnh tĩnh toàn khung kèm hiệu ứng Hero mượt từ lưới PORTRAITS
          Hero(
            tag: 'portrait_${portrait.birdName}',
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(frameColor, Colors.black, 0.25)!,
                    AppTheme.darkBg,
                  ],
                ),
              ),
              child: Image.asset(
                portrait.birdImagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 160, left: 28, right: 28),
                    child: portrait.shoeImagePath == null
                        ? Icon(
                            Icons.photo_outlined,
                            size: 96,
                            color: Colors.white.withValues(alpha: 0.45),
                          )
                        : Image.asset(
                            portrait.shoeImagePath!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.photo_outlined,
                              size: 96,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),

          // Lớp phủ gradient tối phía dưới giúp chữ luôn rõ nét
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.45, 1.0],
                colors: [
                  Color(0x44000000),
                  Color(0x22000000),
                  Color(0xEE0E0E10),
                ],
              ),
            ),
          ),

          // Nút quay lại ở góc trên trái
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: IconButton.filledTonal(
                  tooltip: 'Back',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.45),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
          ),

          // Nội dung câu chuyện & thẻ xem trước đôi giày
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'FAMILY PORTRAIT · STATIC PHOTO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: Color.lerp(frameColor, Colors.white, 0.4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      portrait.birdName.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      portrait.summary,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      portrait.story,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 50,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: portrait.shoeImagePath == null
                                ? const Icon(Icons.directions_run_rounded)
                                : Image.asset(
                                    portrait.shoeImagePath!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.directions_run_rounded,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  portrait.shoeName ?? portrait.birdName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Inspired pair',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            key: const Key('portrait_shop_button'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              onShopShoeId(portrait.shoeId);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: frameColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Shop ${portrait.birdName}',
                              style: const TextStyle(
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
            ),
          ),
        ],
      ),
    );
  }
}
