import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

/// Hiệu ứng lơ lửng + nghiêng nhẹ liên tục kiểu showcase 3D/WebGL nhưng thuần 2D 60fps.
class FloatingMotion extends StatefulWidget {
  const FloatingMotion({
    super.key,
    required this.child,
    this.floatAmplitude = 8.0,
    this.tiltAmplitude = 0.025,
    this.duration = const Duration(milliseconds: 2800),
    this.phaseOffset = 0.0,
    this.enabled = true,
  });

  final Widget child;
  final double floatAmplitude;
  final double tiltAmplitude;
  final Duration duration;
  final double phaseOffset;
  final bool enabled;

  @override
  State<FloatingMotion> createState() => _FloatingMotionState();
}

/// Kiểm tra có đang chạy trong môi trường `flutter test` hay không để tránh
/// vòng lặp animation vô hạn làm timeout `tester.pumpAndSettle()`.
bool get isFootshopTestEnv =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

class _FloatingMotionState extends State<FloatingMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.enabled && !isFootshopTestEnv) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant FloatingMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled && !isFootshopTestEnv) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final angle = (_controller.value * 2 * math.pi) + widget.phaseOffset;
        final dy = math.sin(angle) * widget.floatAmplitude;
        final rot = math.cos(angle) * widget.tiltAmplitude;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: rot,
            child: child,
          ),
        );
      },
    );
  }
}

/// Logo giày stylized chữ `FOOTSHOP` lồng trong phom sneaker giống video gốc (00:00–00:01).
class FootshopLogoMark extends StatelessWidget {
  const FootshopLogoMark({
    super.key,
    required this.color,
    this.size = 24,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final width = size * 2.9;
    return SizedBox(
      width: width,
      height: size,
      child: CustomPaint(
        painter: _FootshopLogoPainter(color: color),
        child: Align(
          alignment: const Alignment(-0.08, 0.22),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'FOOTSHOP',
                style: TextStyle(
                  color: color,
                  fontSize: size * 0.44,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.6,
                  height: 0.9,
                  fontFamilyFallback: const [
                    'Impact',
                    'Barlow Condensed',
                    'Arial Narrow',
                    'sans-serif-condensed',
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FootshopLogoPainter extends CustomPainter {
  const _FootshopLogoPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..strokeWidth = (h * 0.09).clamp(1.5, 4.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Viền thân giày bao quanh chữ FOOTSHOP giống logo gốc ở 00:01
    final upper = Path()
      ..moveTo(w * 0.04, h * 0.78)
      ..lineTo(w * 0.07, h * 0.20)
      ..quadraticBezierTo(w * 0.15, h * 0.08, w * 0.26, h * 0.24)
      ..quadraticBezierTo(w * 0.46, h * 0.18, w * 0.72, h * 0.34)
      ..quadraticBezierTo(w * 0.96, h * 0.44, w * 0.95, h * 0.74)
      ..lineTo(w * 0.04, h * 0.78);
    canvas.drawPath(upper, stroke);

    // Đường đế giày đậm bên dưới
    final sole = Paint()
      ..color = color
      ..strokeWidth = (h * 0.13).clamp(2.0, 6.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.04, h * 0.89),
      Offset(w * 0.95, h * 0.86),
      sole,
    );

    // Điểm nhấn dây buộc cổ giày nhỏ
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.24),
      (h * 0.045).clamp(0.8, 2.5),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _FootshopLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Chú chim nhỏ đậu trên đường dây mảnh phía trên tab đang chọn giống video gốc (00:02–00:53).
class PerchedBirdMark extends StatelessWidget {
  const PerchedBirdMark({
    super.key,
    required this.accentColor,
    this.size = 18,
  });

  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 1.25, size),
      painter: _PerchedBirdPainter(accentColor: accentColor),
    );
  }
}

class _PerchedBirdPainter extends CustomPainter {
  const _PerchedBirdPainter({required this.accentColor});
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()..color = accentColor;
    final wingPaint = Paint()
      ..color = Color.lerp(accentColor, Colors.white, 0.35)!;
    final beakPaint = Paint()..color = const Color(0xFFFFC107);
    final legPaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    // Hai chân bám vào dây
    canvas.drawLine(Offset(w * 0.44, h * 0.72), Offset(w * 0.42, h * 0.95), legPaint);
    canvas.drawLine(Offset(w * 0.56, h * 0.72), Offset(w * 0.58, h * 0.95), legPaint);

    // Đuôi vểnh sang trái
    final tail = Path()
      ..moveTo(w * 0.28, h * 0.52)
      ..lineTo(w * 0.04, h * 0.36)
      ..lineTo(w * 0.14, h * 0.62)
      ..close();
    canvas.drawPath(tail, bodyPaint);

    // Thân chim tròn nhỏ
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.56),
        width: w * 0.54,
        height: h * 0.46,
      ),
      bodyPaint,
    );

    // Đầu chim
    canvas.drawCircle(Offset(w * 0.68, h * 0.34), h * 0.20, bodyPaint);

    // Cánh highlight
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.55),
        width: w * 0.30,
        height: h * 0.22,
      ),
      wingPaint,
    );

    // Mỏ vàng nhỏ hướng phải
    final beak = Path()
      ..moveTo(w * 0.82, h * 0.30)
      ..lineTo(w * 0.98, h * 0.36)
      ..lineTo(w * 0.82, h * 0.41)
      ..close();
    canvas.drawPath(beak, beakPaint);

    // Mắt nhỏ
    canvas.drawCircle(Offset(w * 0.72, h * 0.31), h * 0.045, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(covariant _PerchedBirdPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

/// Overlay hiệu ứng "hộp giày 3D mở nắp, thả giày vào hộp, đóng nắp & bay lên giỏ hàng"
/// sử dụng mô hình thật `assets/models/boxes/footshop_shoebox.glb` (`Lid_Open` & `Lid_Close`).
class ShoeboxDropOverlay {
  static const String defaultBoxModelPath =
      'assets/models/boxes/footshop_shoebox.glb';

  static Future<void> show(
    BuildContext context, {
    required String shoeName,
    required String imagePath,
    required Color accentColor,
    String boxModelPath = defaultBoxModelPath,
  }) async {
    if (isFootshopTestEnv) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late final OverlayEntry entry;
    var removed = false;
    void removeSafely() {
      if (removed) return;
      removed = true;
      if (entry.mounted) {
        entry.remove();
      }
    }

    entry = OverlayEntry(
      builder: (_) => _ShoeboxDropAnimation(
        shoeName: shoeName,
        imagePath: imagePath,
        accentColor: accentColor,
        boxModelPath: boxModelPath,
        onComplete: removeSafely,
      ),
    );
    overlay.insert(entry);
  }
}

class _ShoeboxDropAnimation extends StatefulWidget {
  const _ShoeboxDropAnimation({
    required this.shoeName,
    required this.imagePath,
    required this.accentColor,
    required this.boxModelPath,
    required this.onComplete,
  });

  final String shoeName;
  final String imagePath;
  final Color accentColor;
  final String boxModelPath;
  final VoidCallback onComplete;

  @override
  State<_ShoeboxDropAnimation> createState() => _ShoeboxDropAnimationState();
}

class _ShoeboxDropAnimationState extends State<_ShoeboxDropAnimation>
    with SingleTickerProviderStateMixin {
  final Flutter3DController _boxController = Flutter3DController();
  late final AnimationController _controller;
  Timer? _loadTimeout;
  Timer? _closeTimer;
  Timer? _stopCloseTimer;
  bool _isLoaded = false;
  bool _sequenceStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      });

    // Nếu GLB không tải xong trong 5s (vd chưa restart sau khi sửa pubspec),
    // tự gỡ overlay để không bao giờ bị treo trên màn hình.
    _loadTimeout = Timer(const Duration(seconds: 5), () {
      if (!_isLoaded && mounted) {
        widget.onComplete();
      }
    });
  }

  void _startSequence() {
    if (_sequenceStarted || !mounted) return;
    _sequenceStarted = true;
    _loadTimeout?.cancel();

    // Đặt góc nhìn 3/4 để thấy rõ logo FOOTSHOP trên nắp + tem nhãn mặt trước
    _boxController.setCameraOrbit(28, 62, 118);
    // Mở nắp hộp 3D (Lid_Open dài ~1.25s @ 24fps)
    _boxController.playAnimation(animationName: 'Lid_Open', loopCount: 1);
    _controller.forward();

    // Chuyển sang đóng nắp sau khi giày rơi gọn vào trong hộp (~1.25s)
    _closeTimer = Timer(const Duration(milliseconds: 1250), () {
      if (!mounted) return;
      _boxController.pauseAnimation();
      _boxController.playAnimation(animationName: 'Lid_Close', loopCount: 1);
    });

    // Chốt dừng animation đúng trạng thái đóng (~2.23s) trước khi bay lên giỏ
    _stopCloseTimer = Timer(const Duration(milliseconds: 2230), () {
      if (!mounted) return;
      _boxController.pauseAnimation();
    });
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    _closeTimer?.cancel();
    _stopCloseTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;

          // Khi đang chờ .glb tải, giữ hộp mờ nhẹ cùng vòng xoay nhỏ ở giữa màn hình
          final boxEnter = _isLoaded
              ? Curves.easeOutBack.transform((t / 0.14).clamp(0.0, 1.0))
              : 1.0;
          // Giai đoạn 1 (0.14 -> 0.42): Giày rơi vào trong hộp 3D đang mở nắp
          final shoeDrop =
              Curves.bounceOut.transform(((t - 0.14) / 0.24).clamp(0.0, 1.0));
          final shoeFadeIn = ((t - 0.10) / 0.08).clamp(0.0, 1.0);
          final shoeTuck =
              Curves.easeInCubic.transform(((t - 0.39) / 0.12).clamp(0.0, 1.0));
          // Giai đoạn 2 (0.45 -> 0.80): Lid_Close gập nắp lại
          // Giai đoạn 3 (0.80 -> 1.00): Hộp 3D thu nhỏ & bay vút lên góc trên phải (icon giỏ)
          final flyProgress =
              Curves.easeInCubic.transform(((t - 0.80) / 0.20).clamp(0.0, 1.0));

          final targetDx = screen.width * 0.38;
          final targetDy = -screen.height * 0.42;

          final groupDx = targetDx * flyProgress;
          final groupDy = targetDy * flyProgress;
          final groupScale = boxEnter * (1.0 - 0.78 * flyProgress);
          final groupOpacity = (1.0 - ((t - 0.88) / 0.12).clamp(0.0, 1.0));

          final shoeDy = -96.0 * (1.0 - shoeDrop) + (34.0 * shoeTuck);
          final shoeOpacity = (shoeFadeIn * (1.0 - shoeTuck)).clamp(0.0, 1.0);

          return Center(
            child: Opacity(
              opacity: groupOpacity,
              child: Transform.translate(
                offset: Offset(groupDx, groupDy),
                child: Transform.scale(
                  scale: groupScale.clamp(0.05, 1.25),
                  child: SizedBox(
                    width: 280,
                    height: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Hộp giày 3D thật (footshop_shoebox.glb)
                        Positioned.fill(child: child!),

                        // Vòng chờ gọn khi file .glb đang khởi tạo lần đầu
                        if (!_isLoaded)
                          SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.6,
                              color: widget.accentColor,
                            ),
                          ),

                        // Đôi giày rơi vào trong hộp khi nắp đã mở
                        if (_isLoaded && shoeOpacity > 0.01)
                          Positioned(
                            top: 24 + shoeDy,
                            child: Opacity(
                              opacity: shoeOpacity,
                              child: Transform.rotate(
                                angle: -0.14 * (1.0 - shoeDrop),
                                child: SizedBox(
                                  width: 138,
                                  height: 90,
                                  child: Image.asset(
                                    widget.imagePath,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.directions_run_rounded,
                                      size: 58,
                                      color: widget.accentColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Nhãn tên mẫu giày nhỏ dưới đáy hộp
                        if (_isLoaded)
                          Positioned(
                            bottom: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF141414)
                                    .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '${widget.shoeName.toUpperCase()} · IN THE BOX',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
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
          );
        },
        child: Flutter3DViewer(
          key: ValueKey('drop_box_3d_${widget.boxModelPath}'),
          controller: _boxController,
          src: widget.boxModelPath,
          enableTouch: false,
          activeGestureInterceptor: false,
          progressBarColor: Colors.transparent,
          onLoad: (_) {
            if (!mounted) return;
            setState(() => _isLoaded = true);
            _startSequence();
          },
          onError: (_) {
            if (!mounted) return;
            widget.onComplete();
          },
        ),
      ),
    );
  }
}
