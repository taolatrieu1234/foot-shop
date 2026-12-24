import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import 'footshop_motion.dart';

/// Đĩa xoay 3D lơ lửng (`assets/models/stage/line_disc.glb`) dùng cho trang `LINE`:
/// - Tự động chạy vòng lặp **`Disc_Idle`** (xoay 360° + nhấp nhô + lắc nghiêng UFO).
/// - Khi [swipeToken] tăng → phát **`Disc_SwipeIn`** (~1.0s) rồi quay về `Disc_Idle`.
/// - Khi [bounceToken] tăng → phát **`Disc_Bounce`** (~0.83s) rồi quay về `Disc_Idle`.
/// - Trong `flutter test` (`isFootshopTestEnv`) hoặc khi lỗi tải, giữ vùng trống sạch
///   (không còn đĩa 2.5D cũ).
class LineDisc3DViewer extends StatefulWidget {
  const LineDisc3DViewer({
    super.key,
    required this.accentColor,
    required this.width,
    required this.height,
    this.swipeToken = 0,
    this.bounceToken = 0,
    this.modelPath = 'assets/models/stage/line_disc.glb',
  });

  final Color accentColor;
  final double width;
  final double height;
  final int swipeToken;
  final int bounceToken;
  final String modelPath;

  @override
  State<LineDisc3DViewer> createState() => _LineDisc3DViewerState();
}

class _LineDisc3DViewerState extends State<LineDisc3DViewer> {
  final Flutter3DController _controller = Flutter3DController();
  Timer? _resumeIdleTimer;
  bool _isLoaded = false;
  bool _hasError = false;

  @override
  void dispose() {
    _resumeIdleTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LineDisc3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isLoaded) return;

    if (oldWidget.swipeToken != widget.swipeToken) {
      _playOneShotThenIdle('Disc_SwipeIn', const Duration(milliseconds: 1020));
    } else if (oldWidget.bounceToken != widget.bounceToken) {
      _playOneShotThenIdle('Disc_Bounce', const Duration(milliseconds: 860));
    }
  }

  void _playIdle() {
    if (!mounted || !_isLoaded) return;
    _controller.pauseAnimation();
    _controller.playAnimation(animationName: 'Disc_Idle', loopCount: 0);
  }

  void _playOneShotThenIdle(String animationName, Duration duration) {
    _resumeIdleTimer?.cancel();
    _controller.pauseAnimation();
    _controller.playAnimation(animationName: animationName, loopCount: 1);
    _resumeIdleTimer = Timer(duration, _playIdle);
  }

  @override
  Widget build(BuildContext context) {
    if (isFootshopTestEnv || _hasError) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Hào quang bóng đổ mềm đổi màu theo đôi giày đang chọn
          Positioned(
            bottom: widget.height * 0.22,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              width: widget.width * 0.78,
              height: widget.height * 0.22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withValues(alpha: 0.30),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),

          // Mô hình đĩa xoay 3D lơ lửng thật (không chặn thao tác kéo giày / vuốt PageView)
          Positioned.fill(
            child: IgnorePointer(
              child: Flutter3DViewer(
                key: ValueKey('line_disc_${widget.modelPath}'),
                controller: _controller,
                src: widget.modelPath,
                enableTouch: false,
                activeGestureInterceptor: false,
                progressBarColor: Colors.transparent,
                onLoad: (_) {
                  if (!mounted) return;
                  setState(() => _isLoaded = true);
                  // Đưa camera lại gần (72%) ở góc 3/4 hơi thấp để đĩa phủ rộng ngang đế giày
                  _controller.setCameraOrbit(0, 74, 72);
                  _playIdle();
                },
                onError: (_) {
                  if (!mounted) return;
                  setState(() {
                    _hasError = true;
                    _isLoaded = false;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
