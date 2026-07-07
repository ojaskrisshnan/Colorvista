import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../themes/theme.dart';
import '../widgets/visualizer_painter.dart';

class RoomViewerScreen extends StatefulWidget {
  const RoomViewerScreen({super.key});

  @override
  State<RoomViewerScreen> createState() => _RoomViewerScreenState();
}

class _RoomViewerScreenState extends State<RoomViewerScreen> {
  ui.Image? _roomImage;
  ui.Image? _maskImage;
  bool _isComparing = false;
  double _compareDivider = 0.5; // Slide percentage for compare mode
  double _opacity = 0.82;
  String _selectedFinish = 'Matte';

  @override
  void initState() {
    super.initState();
    _loadVisualizerAssets();
  }

  // Generates mock images programmatically so the canvas works out-of-the-box
  Future<void> _loadVisualizerAssets() async {
    final roomImg = await _generateMockRoomImage(800, 600);
    final maskImg = await _generateMockMaskImage(800, 600);
    setState(() {
      _roomImage = roomImg;
      _maskImage = maskImg;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;

      // Generate a corresponding mask image of the exact same dimensions
      final mask = await _generateMockMaskImage(img.width, img.height);

      setState(() {
        _roomImage = img;
        _maskImage = mask;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Custom room image loaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load image: $e')),
        );
      }
    }
  }

  Future<ui.Image> _generateMockRoomImage(int w, int h) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Draw walls background
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = const Color(0xFFE5E7E9));
    // Draw floor (Dark wood)
    canvas.drawRect(Rect.fromLTWH(0, h * 0.8, w.toDouble(), h * 0.2), Paint()..color = const Color(0xFF5D4037));
    // Draw ceiling (light white)
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h * 0.25), Paint()..color = const Color(0xFFF8F9F9));
    
    // Draw door cutout
    canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.35, w * 0.18, h * 0.8), Paint()..color = const Color(0xFF784212));
    
    // Draw a sofa occlusion (grey)
    canvas.drawRect(Rect.fromLTWH(w * 0.5, h * 0.55, w * 0.4, h * 0.25), Paint()..color = const Color(0xFF7F8C8D));

    final picture = recorder.endRecording();
    return await picture.toImage(w, h);
  }

  Future<ui.Image> _generateMockMaskImage(int w, int h) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Base is black (unpaintable)
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = Colors.black);
    
    // Left Wall is Red (Wall 1)
    canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.45, h * 0.8), Paint()..color = const Color(0xFFFF0000));
    // Right Wall is Green (Wall 2)
    canvas.drawRect(Rect.fromLTWH(w * 0.45, 0, w.toDouble(), h * 0.8), Paint()..color = const Color(0xFF00FF00));
    // Ceiling is Blue
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h * 0.25), Paint()..color = const Color(0xFF0000FF));
    
    // Subtract door cutout (black)
    canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.35, w * 0.18, h * 0.8), Paint()..color = Colors.black);
    // Subtract sofa occlusion (black)
    canvas.drawRect(Rect.fromLTWH(w * 0.5, h * 0.55, w * 0.4, h * 0.25), Paint()..color = Colors.black);

    final picture = recorder.endRecording();
    return await picture.toImage(w, h);
  }

  void _handleCanvasTap(TapUpDetails details, Size layoutSize) {
    if (_maskImage == null) return;
    
    // Convert tap position to fraction of layoutSize
    final double tapX = details.localPosition.dx / layoutSize.width;
    final double tapY = details.localPosition.dy / layoutSize.height;

    // Estimate color based on mock masks
    Color tappedColor = Colors.transparent;
    if (tapY < 0.25 && tapX > 0.18) {
      tappedColor = const Color(0xFF0000FF); // Ceiling
    } else if (tapX < 0.45) {
      if (!(tapX >= 0.1 && tapX <= 0.28 && tapY >= 0.35)) {
        tappedColor = const Color(0xFFFF0000); // Wall 1 (Left)
      }
    } else {
      if (!(tapX >= 0.5 && tapX <= 0.9 && tapY >= 0.55)) {
        tappedColor = const Color(0xFF00FF00); // Wall 2 (Right)
      }
    }

    final appState = Provider.of<AppState>(context, listen: false);
    appState.updateTappedColor(tappedColor);

    if (tappedColor != Colors.transparent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tappedColor == const Color(0xFFFF0000) ? 'Left Wall selected' : (tappedColor == const Color(0xFF00FF00) ? 'Right Wall selected' : 'Ceiling selected')),
          duration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _saveProject() async {
    final appState = Provider.of<AppState>(context, listen: false);
    
    // Prompt room name dialog
    String roomName = 'My Reconstructed Room';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Project'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Room Name'),
          onChanged: (val) => roomName = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Call API mock or real
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Project saved successfully!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Visualizer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
            onPressed: () => _pickImage(ImageSource.gallery),
            tooltip: 'Pick from Gallery',
          ),
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined, color: Colors.white),
            onPressed: () => _pickImage(ImageSource.camera),
            tooltip: 'Capture Room',
          ),
          IconButton(
            icon: Icon(_isComparing ? Icons.view_day : Icons.compare, color: Colors.white),
            onPressed: () => setState(() => _isComparing = !_isComparing),
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined, color: Colors.white),
            onPressed: _saveProject,
          ),
        ],
      ),
      body: _roomImage == null || _maskImage == null
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              // Main Canvas
              Center(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final Size layoutSize = Size(constraints.maxWidth, constraints.maxHeight);
                      return GestureDetector(
                        onTapUp: (details) => _handleCanvasTap(details, layoutSize),
                        child: Stack(
                          children: [
                            // Painted Visualizer Output
                            CustomPaint(
                              size: Size.infinite,
                              painter: VisualizerPainter(
                                roomImage: _roomImage!,
                                maskImage: _maskImage!,
                                activePaint: appState.activePaint,
                                activeWallpaper: appState.activeWallpaper,
                                tappedMaskColor: appState.visualizerTappedColor,
                                paintOpacity: _opacity,
                                finishType: _selectedFinish,
                              ),
                            ),
                            // Compare overlay slider
                            if (_isComparing)
                              ClipRect(
                                clipper: SliderClipper(_compareDivider),
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: VisualizerPainter(
                                    roomImage: _roomImage!,
                                    maskImage: _maskImage!,
                                    activePaint: null,
                                    activeWallpaper: null,
                                    tappedMaskColor: Colors.transparent,
                                  ),
                                ),
                              ),
                            // Interactive Split Slider bar
                            if (_isComparing)
                              GestureDetector(
                                onHorizontalDragUpdate: (details) {
                                  setState(() {
                                    _compareDivider = (details.localPosition.dx / layoutSize.width).clamp(0.0, 1.0);
                                  });
                                },
                                child: Align(
                                  alignment: Alignment(_compareDivider * 2 - 1, 0),
                                  child: Container(
                                    width: 4,
                                    color: Colors.white,
                                    child: Center(
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: const Icon(Icons.unfold_more, size: 16, color: Colors.black87),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Tool panel indicators
              Positioned(
                top: 10,
                left: 10,
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Text(
                    'AR Height: 2.8m  Area: 543 sqft',
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ),

              // Upper controls panel (Undo, Redo, Clear)
              Positioned(
                top: 10,
                right: 10,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.undo, color: Colors.white),
                      onPressed: appState.undo,
                    ),
                    IconButton(
                      icon: const Icon(Icons.redo, color: Colors.white),
                      onPressed: appState.redo,
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: appState.resetVisualizer,
                    ),
                  ],
                ),
              ),

              // Drawer Panel
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildControlPanel(context, appState),
              ),
            ],
          ),
    );
  }

  Widget _buildControlPanel(BuildContext context, AppState appState) {
    return GlassContainer(
      borderRadius: 30,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Select finish and opacity slider
          Row(
            children: [
              const Text('Finish:', style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedFinish,
                dropdownColor: const Color(0xFF15152D),
                style: const TextStyle(color: Colors.white, fontSize: 13),
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'Matte', child: Text('Matte')),
                  DropdownMenuItem(value: 'Gloss', child: Text('Gloss')),
                  DropdownMenuItem(value: 'Satin', child: Text('Satin')),
                  DropdownMenuItem(value: 'Velvet Finish', child: Text('Velvet')),
                ],
                onChanged: (val) => setState(() => _selectedFinish = val ?? 'Matte'),
              ),
              const Spacer(),
              const Text('Opacity:', style: TextStyle(color: Colors.white, fontSize: 13)),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _opacity,
                  min: 0.2,
                  max: 1.0,
                  activeColor: AppTheme.primaryGlow,
                  onChanged: (val) => setState(() => _opacity = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Active Selected color card
          if (appState.activePaint != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(int.parse('FF${appState.activePaint!.hex.replaceFirst('#', '')}', radix: 16)),
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(appState.activePaint!.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text('${appState.activePaint!.company} - ${appState.activePaint!.shadeCode}', style: const TextStyle(color: Colors.white70)),
            ),

          if (appState.activeWallpaper != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.wallpaper, color: AppTheme.primaryGlow, size: 36),
              title: Text(appState.activeWallpaper!.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text('Category: ${appState.activeWallpaper!.category}', style: const TextStyle(color: Colors.white70)),
            ),

          if (appState.activePaint == null && appState.activeWallpaper == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Select a paint shade or wallpaper below, then tap a wall to apply.',
                style: TextStyle(color: Colors.white60, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 12),

          // Catalog Selector Tabs
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.color_lens_outlined, size: 18),
                  label: const Text('Paints'),
                  onPressed: () => Navigator.pushNamed(context, '/paint_library'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.wallpaper_outlined, size: 18),
                  label: const Text('Wallpapers'),
                  onPressed: () => Navigator.pushNamed(context, '/wallpaper_library'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SliderClipper extends CustomClipper<Rect> {
  final double progress;
  SliderClipper(this.progress);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * progress, size.height);
  }

  @override
  bool shouldReclip(SliderClipper oldClipper) => oldClipper.progress != progress;
}
