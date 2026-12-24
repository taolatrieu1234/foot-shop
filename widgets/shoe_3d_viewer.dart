import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import 'footshop_motion.dart';

/// Widget hiển thị thuần mô hình giày 3D `.glb` xoay tương tác 360° bằng
/// `flutter_3d_controller` (hỗ trợ Android, iOS, macOS, Web, Windows).
///
/// - Không dùng ảnh 2D làm nền chờ hay chuyển đổi 2D: hiển thị vòng xoay tải
///   trong lúc file `.glb` khởi tạo, và hiện nút thử lại nếu tải lỗi.
/// - Trong môi trường widget test (`isFootshopTestEnv`), render icon 3D tĩnh
///   để tránh tạo WebView/platform view giúp `pumpAndSettle()` ổn định.
class Shoe3DViewer extends StatefulWidget {
  const Shoe3DViewer({
    super.key,
    required this.modelPath,
    required this.accentColor,
    this.width,
    this.height,
    this.autoRotate = false,
    this.showControls = true,
    this.darkSurface = false,
    this.enableTouch = true,
  });

  final String modelPath;
  final Color accentColor;
  final double? width;
  final double? height;
  final bool autoRotate;
  final bool showControls;
  final bool darkSurface;
  final bool enableTouch;

  @override
  State<Shoe3DViewer> createState() => _Shoe3DViewerState();
}

class _Shoe3DViewerState extends State<Shoe3DViewer> {
  late Flutter3DController _controller;
  bool _isLoaded = false;
  bool _hasError = false;
  bool _isAutoRotating = false;
  int _reloadToken = 0;

  @override
  void initState() {
    super.initState();
    _controller = Flutter3DController();
    _isAutoRotating = widget.autoRotate;
  }

  @override
  void didUpdateWidget(covariant Shoe3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.modelPath != widget.modelPath) {
      _controller = Flutter3DController();
      _isLoaded = false;
      _hasError = false;
      _isAutoRotating = widget.autoRotate;
    } else if (oldWidget.autoRotate != widget.autoRotate && _isLoaded) {
      _isAutoRotating = widget.autoRotate;
      if (_isAutoRotating) {
        _controller.startRotation(rotationSpeed: 18);
      } else {
        _controller.pauseRotation();
      }
    }
  }

  void _toggleAutoRotate() {
    if (!_isLoaded) return;
    setState(() => _isAutoRotating = !_isAutoRotating);
    if (_isAutoRotating) {
      _controller.startRotation(rotationSpeed: 18);
    } else {
      _controller.pauseRotation();
    }
  }

  void _retryLoad() {
    setState(() {
      _controller = Flutter3DController();
      _isLoaded = false;
      _hasError = false;
      _isAutoRotating = widget.autoRotate;
      _reloadToken++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isFootshopTestEnv) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(
          child: Icon(
            Icons.view_in_ar_rounded,
            size: 64,
            color: widget.accentColor.withValues(alpha: 0.75),
          ),
        ),
      );
    }

    final badgeBg = widget.darkSurface
        ? Colors.black.withValues(alpha: 0.48)
        : Colors.white.withValues(alpha: 0.88);
    final badgeFg = widget.darkSurface ? Colors.white : const Color(0xFF1A1A1E);
    final badgeBorder = widget.darkSurface
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.black.withValues(alpha: 0.08);

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Trình xem 3D tương tác 360° (không vẽ ảnh 2D phía sau).
          // Luôn truyền `enableTouch: true` xuống Flutter3DViewer vì
          // `ModelViewerState.didUpdateWidget` trên Web không cập nhật lại
          // thuộc tính `camera-controls` sau lần mount đầu tiên; khóa/mở
          // thao tác kéo bằng `IgnorePointer` để không phải reload file .glb.
          if (!_hasError)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !widget.enableTouch,
                child: Flutter3DViewer(
                  key: ValueKey('${widget.modelPath}_$_reloadToken'),
                  controller: _controller,
                  src: widget.modelPath,
                  enableTouch: true,
                  activeGestureInterceptor: true,
                  progressBarColor: widget.accentColor,
                  onLoad: (_) {
                    if (!mounted) return;
                    setState(() => _isLoaded = true);
                    if (_isAutoRotating) {
                      _controller.startRotation(rotationSpeed: 18);
                    }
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

          // Vòng xoay nhỏ gọn trong lúc .glb đang tải
          if (!_isLoaded && !_hasError)
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: widget.darkSurface
                    ? Colors.white.withValues(alpha: 0.85)
                    : widget.accentColor,
              ),
            ),

          // Thông báo + nút thử lại nếu tải 3D thất bại
          if (_hasError)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.view_in_ar_outlined,
                  size: 36,
                  color: badgeFg.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 6),
                Text(
                  '3D unavailable',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeFg.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 8),
                _ControlPill(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  tooltip: 'Retry loading 3D',
                  bg: badgeBg,
                  fg: widget.accentColor,
                  border: badgeBorder,
                  onTap: _retryLoad,
                ),
              ],
            ),

          // Nút điều khiển bật/tắt tự xoay gọn ở góc dưới phải
          if (widget.showControls && !_hasError && _isLoaded)
            Positioned(
              right: 6,
              bottom: 6,
              child: _ControlPill(
                icon: _isAutoRotating
                    ? Icons.pause_rounded
                    : Icons.sync_rounded,
                tooltip: _isAutoRotating ? 'Pause spin' : 'Auto spin',
                bg: badgeBg,
                fg: _isAutoRotating ? widget.accentColor : badgeFg,
                border: badgeBorder,
                onTap: _toggleAutoRotate,
              ),
            ),
        ],
      ),
    );
  }
}

class _ControlPill extends StatelessWidget {
  const _ControlPill({
    required this.icon,
    required this.tooltip,
    required this.bg,
    required this.fg,
    required this.border,
    required this.onTap,
    this.label,
  });

  final IconData icon;
  final String tooltip;
  final Color bg;
  final Color fg;
  final Color border;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 9 : 7,
              vertical: 5,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: fg),
                if (label != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: fg,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
