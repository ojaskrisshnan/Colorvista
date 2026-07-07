import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/models.dart';

class VisualizerPainter extends CustomPainter {
  final ui.Image roomImage;
  final ui.Image maskImage;
  final PaintShade? activePaint;
  final WallpaperTexture? activeWallpaper;
  final Color tappedMaskColor;
  final double paintOpacity; // Adjusts how strongly color is applied
  final String finishType;    // Matte, Gloss, Satin, Velvet

  VisualizerPainter({
    required this.roomImage,
    required this.maskImage,
    required this.activePaint,
    required this.activeWallpaper,
    required this.tappedMaskColor,
    this.paintOpacity = 0.82,
    this.finishType = 'Matte',
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect destRect = Offset.zero & size;
    final Rect srcRect = Rect.fromLTWH(0, 0, roomImage.width.toDouble(), roomImage.height.toDouble());
    final Rect maskSrcRect = Rect.fromLTWH(0, 0, maskImage.width.toDouble(), maskImage.height.toDouble());

    // 1. Draw original room image
    final basePaint = Paint()..filterQuality = ui.FilterQuality.high;
    canvas.drawImageRect(roomImage, srcRect, destRect, basePaint);

    // 2. Check if a wall was selected and color/wallpaper is active
    if (tappedMaskColor != Colors.transparent && (activePaint != null || activeWallpaper != null)) {
      // Determine the blending mode for the selected paint finish
      BlendMode blendMode;
      switch (finishType) {
        case 'Gloss':
          blendMode = BlendMode.overlay; // overlay keeps shiny highlights
          break;
        case 'Satin':
        case 'Pearl Finish':
          blendMode = BlendMode.hardLight;
          break;
        case 'Velvet Finish':
          blendMode = BlendMode.color; // preserves color detail luminosity
          break;
        case 'Matte':
        default:
          blendMode = BlendMode.multiply; // multiply retains shadow depth
          break;
      }

      // 3. Save a compositing layer for blending color on the wall
      final layerPaint = Paint()..blendMode = blendMode;
      canvas.saveLayer(destRect, layerPaint);

      // 4. Draw the mask image, filtering it to turn the selected wall channel (R, G, or B) into white
      final ColorFilter? matrixFilter = _getMatrixFilter(tappedMaskColor);
      if (matrixFilter != null) {
        final maskPaint = Paint()
          ..filterQuality = ui.FilterQuality.high;
        
        // Save layer for masking
        canvas.saveLayer(destRect, Paint());
        
        // Draw filtered white mask
        maskPaint.colorFilter = matrixFilter;
        canvas.drawImageRect(maskImage, maskSrcRect, destRect, maskPaint);
        
        // Composite color or wallpaper inside mask
        if (activePaint != null) {
          final hexStr = activePaint!.hex.replaceFirst('#', '');
          final colorVal = int.parse('FF$hexStr', radix: 16);
          final fillPaint = Paint()
            ..color = Color(colorVal).withOpacity(paintOpacity)
            ..blendMode = BlendMode.srcIn;
          
          canvas.drawRect(destRect, fillPaint);
        } else if (activeWallpaper != null) {
          // If wallpaper is selected, we can paint a colored wallpaper mock pattern
          // Inside the production app, the wallpaper pattern would load from assets
          // We simulate this by filling with a textured pattern canvas drawing
          final fillPaint = Paint()..blendMode = BlendMode.srcIn;
          canvas.drawRect(destRect, fillPaint);
          
          // Draw subtle pattern stripes/lines on top to simulate wallpaper textures
          final patternPaint = Paint()
            ..color = Colors.black.withOpacity(0.12)
            ..strokeWidth = 2.0
            ..blendMode = BlendMode.srcIn;
            
          for (double x = 0; x < size.width; x += 15) {
            canvas.drawLine(Offset(x, 0), Offset(x, size.height), patternPaint);
          }
        }
        
        canvas.restore(); // Restore mask compositing layer
      }

      canvas.restore(); // Restore main overlay blend layer
    }
  }

  // Identifies which wall was selected based on the tapped color's RGB channel in the mask image
  ColorFilter? _getMatrixFilter(Color color) {
    // Wall 1 (Red channel in mask)
    if (color.red > 150 && color.green < 100 && color.blue < 100) {
      return const ColorFilter.matrix(<double>[
        0, 0, 0, 0, 255, // Red output
        0, 0, 0, 0, 255, // Green output
        0, 0, 0, 0, 255, // Blue output
        1, 0, 0, 0, 0,   // Alpha is Red channel
      ]);
    }
    // Wall 2 (Green channel in mask)
    else if (color.green > 150 && color.red < 100 && color.blue < 100) {
      return const ColorFilter.matrix(<double>[
        0, 0, 0, 0, 255,
        0, 0, 0, 0, 255,
        0, 0, 0, 0, 255,
        0, 1, 0, 0, 0,   // Alpha is Green channel
      ]);
    }
    // Ceiling (Blue channel in mask)
    else if (color.blue > 150 && color.red < 100 && color.green < 100) {
      return const ColorFilter.matrix(<double>[
        0, 0, 0, 0, 255,
        0, 0, 0, 0, 255,
        0, 0, 0, 0, 255,
        0, 0, 1, 0, 0,   // Alpha is Blue channel
      ]);
    }
    
    // Nothing matches (tapping black/occluded elements)
    return null;
  }

  @override
  bool shouldRepaint(covariant VisualizerPainter oldDelegate) {
    return oldDelegate.roomImage != roomImage ||
        oldDelegate.maskImage != maskImage ||
        oldDelegate.activePaint != activePaint ||
        oldDelegate.activeWallpaper != activeWallpaper ||
        oldDelegate.tappedMaskColor != tappedMaskColor ||
        oldDelegate.paintOpacity != paintOpacity ||
        oldDelegate.finishType != finishType;
  }
}
