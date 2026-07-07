import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class PanoramaViewer extends StatefulWidget {
  final ui.Image panoramaImage;
  final Function(Offset localOffset)? onTap;

  const PanoramaViewer({
    super.key,
    required this.panoramaImage,
    this.onTap,
  });

  @override
  State<PanoramaViewer> createState() => _PanoramaViewerState();
}

class _PanoramaViewerState extends State<PanoramaViewer> {
  double _yaw = 0.0;   // Horizontal rotation (angle in radians)
  double _pitch = 0.0; // Vertical rotation
  double _zoom = 1.0;  // Zoom factor

  Offset? _lastFocalPoint;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (details) {
        _lastFocalPoint = details.localFocalPoint;
      },
      onScaleUpdate: (details) {
        setState(() {
          // Handle zoom
          _zoom = (_zoom * details.scale).clamp(0.8, 2.5);

          // Handle rotation drags
          if (_lastFocalPoint != null) {
            final double dx = details.localFocalPoint.dx - _lastFocalPoint!.dx;
            final double dy = details.localFocalPoint.dy - _lastFocalPoint!.dy;
            
            // Adjust sensitivity
            _yaw -= dx * 0.005 / _zoom;
            _pitch += dy * 0.005 / _zoom;
            
            // Clamp pitch (vertical view range)
            _pitch = _pitch.clamp(-math.pi / 4, math.pi / 4);
            
            // Wrap yaw (horizontal continuous rotation)
            if (_yaw > math.pi) _yaw -= 2 * math.pi;
            if (_yaw < -math.pi) _yaw += 2 * math.pi;
          }
          _lastFocalPoint = details.localFocalPoint;
        });
      },
      onScaleEnd: (details) {
        _lastFocalPoint = null;
      },
      onTapUp: (details) {
        if (widget.onTap != null) {
          // Map screen coordinate back to panorama pixel coordinate based on yaw and pitch
          final Size size = context.size ?? const Size(400, 300);
          final Offset pImageCoord = _screenToImageCoords(details.localPosition, size);
          widget.onTap!(pImageCoord);
        }
      },
      child: CustomPaint(
        size: Size.infinite,
        painter: PanoramaPainter(
          image: widget.panoramaImage,
          yaw: _yaw,
          pitch: _pitch,
          zoom: _zoom,
        ),
      ),
    );
  }

  // Helper mapping screen tap coordinates into flat 2D panorama image coordinates (0.0 to 1.0 relative)
  Offset _screenToImageCoords(Offset screenOffset, Size size) {
    final double halfW = size.width / 2;
    final double halfH = size.height / 2;

    // Relative offset from center
    final double dx = (screenOffset.dx - halfW) / halfW;
    final double dy = (screenOffset.dy - halfH) / halfH;

    // Map screen x/y based on current viewpoint angles
    double tapYaw = _yaw + dx * (math.pi / 4) / _zoom;
    double tapPitch = _pitch - dy * (math.pi / 6) / _zoom;

    // Wrap yaw around [0, 1]
    double xFrac = (tapYaw + math.pi) / (2 * math.pi);
    xFrac = xFrac.clamp(0.0, 1.0);
    
    // Map pitch around [0, 1]
    double yFrac = (math.pi/4 - tapPitch) / (math.pi/2);
    yFrac = yFrac.clamp(0.0, 1.0);

    // Map to absolute image coordinates
    return Offset(
      xFrac * widget.panoramaImage.width,
      yFrac * widget.panoramaImage.height,
    );
  }
}

class PanoramaPainter extends CustomPainter {
  final ui.Image image;
  final double yaw;
  final double pitch;
  final double zoom;

  PanoramaPainter({
    required this.image,
    required this.yaw,
    required this.pitch,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double viewW = size.width;
    final double viewH = size.height;

    // Cylindrical coordinates mapping
    // We render sections of the 360 panorama image based on yaw/pitch
    final double imgW = image.width.toDouble();
    final double imgH = image.height.toDouble();

    // Map yaw [-pi, pi] to pixel offset
    final double centerPX = ((yaw + math.pi) / (2 * math.pi)) * imgW;
    
    // Width of the source sector to draw based on zoom
    final double srcW = (imgW / 4) / zoom;
    final double srcH = (imgH / 1.5) / zoom;

    // Calculate source rect boundaries
    double srcX = centerPX - (srcW / 2);
    // Vertical center adjustment using pitch
    final double pitchFrac = (pitch + math.pi/4) / (math.pi/2); // 0.0 to 1.0
    final double centerY = imgH * (1.0 - pitchFrac);
    double srcY = centerY - (srcH / 2);

    // Clamp vertical source crop
    srcY = srcY.clamp(0.0, imgH - srcH);

    final Rect destRect = Offset.zero & size;

    if (srcX >= 0 && srcX + srcW <= imgW) {
      // Direct single crop draw
      final Rect srcRect = Rect.fromLTWH(srcX, srcY, srcW, srcH);
      canvas.drawImageRect(image, srcRect, destRect, Paint());
    } else {
      // Loop-around drawing if the window cuts past the right edge
      if (srcX < 0) {
        // Draw left side wrap-around
        final double leftW = -srcX;
        final Rect srcRect1 = Rect.fromLTWH(imgW - leftW, srcY, leftW, srcH);
        final Rect destRect1 = Rect.fromLTWH(0, 0, (leftW / srcW) * viewW, viewH);
        canvas.drawImageRect(image, srcRect1, destRect1, Paint());

        // Draw rest of image
        final double rightW = srcW - leftW;
        final Rect srcRect2 = Rect.fromLTWH(0, srcY, rightW, srcH);
        final Rect destRect2 = Rect.fromLTWH((leftW / srcW) * viewW, 0, viewW, viewH);
        canvas.drawImageRect(image, srcRect2, destRect2, Paint());
      } else {
        // Draw right side wrap-around
        final double leftW = imgW - srcX;
        final Rect srcRect1 = Rect.fromLTWH(srcX, srcY, leftW, srcH);
        final Rect destRect1 = Rect.fromLTWH(0, 0, (leftW / srcW) * viewW, viewH);
        canvas.drawImageRect(image, srcRect1, destRect1, Paint());

        // Draw wrapped right side
        final double rightW = srcW - leftW;
        final Rect srcRect2 = Rect.fromLTWH(0, srcY, rightW, srcH);
        final Rect destRect2 = Rect.fromLTWH((leftW / srcW) * viewW, 0, viewW, viewH);
        canvas.drawImageRect(image, srcRect2, destRect2, Paint());
      }
    }
  }

  @override
  bool shouldRepaint(covariant PanoramaPainter oldDelegate) {
    return oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.zoom != zoom ||
        oldDelegate.image != image;
  }
}
