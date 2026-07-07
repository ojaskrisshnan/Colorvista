import 'dart:async';
import 'package:flutter/material.dart';
import '../themes/theme.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  String _scanMode = 'Photo'; // Photo, Panorama, Walkthrough
  bool _isRecording = false;
  double _scanProgress = 0.0;
  Timer? _scanTimer;

  void _toggleCapture() {
    if (_scanMode == 'Photo') {
      // Instantly capture and open visualizer
      _showStitchingOverlay();
    } else {
      // Toggle recording / scanning timer
      setState(() {
        _isRecording = !_isRecording;
        _scanProgress = 0.0;
      });

      if (_isRecording) {
        _scanTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
          setState(() {
            _scanProgress += 0.05;
            if (_scanProgress >= 1.0) {
              _scanProgress = 1.0;
              timer.cancel();
              _isRecording = false;
              _showStitchingOverlay();
            }
          });
        });
      } else {
        _scanTimer?.cancel();
      }
    }
  }

  void _showStitchingOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGlow)),
              const SizedBox(height: 20),
              Text(
                _scanMode == 'Panorama' ? 'Stitching 360° Panorama...' : 'Segmenting Walls with AI...',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Running YOLOv11 & SAM mask occlusion models',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );

    // Simulate ML processing delay
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        Navigator.pop(context); // Close dialog
        Navigator.pushReplacementNamed(context, '/room_viewer');
      }
    });
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Simulated Camera Preview
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [
                  Color(0xFF2C3E50),
                  Colors.black,
                ],
              ),
            ),
            child: Center(
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.camera_outlined,
                  size: 150,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),

          // Alignment Grid / Guides for Panorama
          if (_scanMode == 'Panorama') _buildPanoramaGuides(),

          // AR Level Indicator
          _buildARLevelIndicator(),

          // Upper Controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'AI Room Scanner',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.flash_off, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),

          // Bottom Scanning HUD
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPanel(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPanoramaGuides() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 250,
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.primaryGlow.withOpacity(0.5), width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'ALIGN WITH HORIZON',
                style: TextStyle(color: AppTheme.primaryGlow, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_isRecording) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: _scanProgress,
                backgroundColor: Colors.white12,
                color: AppTheme.primaryGlow,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildARLevelIndicator() {
    return Positioned(
      left: 20,
      top: 150,
      child: Column(
        children: [
          const Icon(Icons.height, color: Colors.white70, size: 20),
          const SizedBox(height: 4),
          Container(
            width: 4,
            height: 120,
            color: Colors.white12,
            child: Align(
              alignment: const Alignment(0, -0.2),
              child: Container(width: 8, height: 8, color: AppTheme.primaryGlow),
            ),
          ),
          const SizedBox(height: 4),
          const Text('2.8m', style: TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      decoration: const BoxDecoration(
        color: Color(0xD0000000),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Select Scan Mode Tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildModeTab('Photo'),
              const SizedBox(width: 16),
              _buildModeTab('Panorama'),
              const SizedBox(width: 16),
              _buildModeTab('Walkthrough'),
            ],
          ),
          const SizedBox(height: 24),

          // Main Shutter Button
          GestureDetector(
            onTap: _toggleCapture,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.redAccent : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: _isRecording
                  ? const Center(child: Icon(Icons.stop, color: Colors.black, size: 30))
                  : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(String mode) {
    final bool active = _scanMode == mode;
    return GestureDetector(
      onTap: () {
        if (!_isRecording) {
          setState(() => _scanMode = mode);
        }
      },
      child: Text(
        mode.toUpperCase(),
        style: TextStyle(
          color: active ? AppTheme.primaryGlow : Colors.white54,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
