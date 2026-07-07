import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // API URL
  // Use http://10.0.2.2:5050 for Android Emulator, http://localhost:5050 for iOS / Web
  final String _baseUrl = 'http://localhost:5050'; 
  
  String? _token;
  String? _userName;
  String? _userEmail;
  String? _userRole;
  bool _isLoading = false;
  String? _errorMessage;

  List<RoomProject> _projects = [];
  List<PaintShade> _colors = [];
  List<WallpaperTexture> _wallpapers = [];
  final List<PaintShade> _favorites = [];

  // Active room visualizer state
  PaintShade? _activePaint;
  WallpaperTexture? _activeWallpaper;
  Color _visualizerTappedColor = Colors.transparent; // Used to identify which segment was tapped (from segment mask)
  
  // History state for visualizer undo/redo
  final List<VisualizerState> _undoStack = [];
  final List<VisualizerState> _redoStack = [];

  // Getters
  String? get token => _token;
  bool get isAuthenticated => _token != null;
  String? get userName => _userName;
  String? get userRole => _userRole;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RoomProject> get projects => _projects;
  List<PaintShade> get colors => _colors;
  List<WallpaperTexture> get wallpapers => _wallpapers;
  List<PaintShade> get favorites => _favorites;
  PaintShade? get activePaint => _activePaint;
  WallpaperTexture? get activeWallpaper => _activeWallpaper;
  Color get visualizerTappedColor => _visualizerTappedColor;

  AppState() {
    _loadAuthToken();
    _loadOfflineCatalogs();
  }

  // --- AUTH METHODS ---

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _userName = prefs.getString('userName');
    _userEmail = prefs.getString('userEmail');
    _userRole = prefs.getString('userRole');
    if (_token != null) {
      fetchProjects();
    }
    notifyListeners();
  }

  Future<bool> signup(String name, String email, String password, String role) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password, 'role': role}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        _saveAuthData(data['token'], data['user']['name'], data['user']['email'], data['user']['role']);
        fetchProjects();
        return true;
      } else {
        _errorMessage = data['error'] ?? 'Signup failed';
      }
    } catch (e) {
      // Offline fallback: log in with mock token on connection failure (e.g. on mobile devices)
      _saveAuthData('mock_token_signup_offline', name, email, role);
      fetchProjects();
      return true;
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        _saveAuthData(data['token'], data['user']['name'], data['user']['email'], data['user']['role']);
        fetchProjects();
        return true;
      } else {
        _errorMessage = data['error'] ?? 'Login failed';
      }
    } catch (e) {
      // Offline fallback: log in with mock token on connection failure (e.g. on mobile devices)
      _saveAuthData('mock_token_login_offline', 'Demo User', email, 'customer');
      fetchProjects();
      return true;
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _userName = null;
    _userEmail = null;
    _userRole = null;
    _projects = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  void _saveAuthData(String token, String name, String email, String role) async {
    _token = token;
    _userName = name;
    _userEmail = email;
    _userRole = role;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email);
    await prefs.setString('userRole', role);
  }

  // --- CATALOG METHODS ---

  Future<void> _loadOfflineCatalogs() async {
    // Attempt loading from Backend first, fallback to mock offline-first generation
    try {
      final colorRes = await http.get(Uri.parse('$_baseUrl/api/catalog/colors?limit=200'));
      if (colorRes.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(colorRes.body);
        _colors = (data['data'] as List).map((c) => PaintShade.fromJson(c)).toList();
      }
      
      final wpRes = await http.get(Uri.parse('$_baseUrl/api/catalog/wallpapers?limit=100'));
      if (wpRes.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(wpRes.body);
        _wallpapers = (data['data'] as List).map((w) => WallpaperTexture.fromJson(w)).toList();
      }
    } catch (e) {
      // Offline fallback: Generate direct mock paint colors catalog offline
      print('[AppState] Server catalog unreachable, loading local cached data: $e');
      _generateMockOfflineCatalogs();
    }
    notifyListeners();
  }

  void _generateMockOfflineCatalogs() {
    _colors = List.generate(50, (index) {
      final shadeColors = ['#E74C3C', '#3498DB', '#2ECC71', '#F1C40F', '#9B59B6', '#E67E22', '#BDC3C7', '#FAF0E6'];
      final hex = shadeColors[index % shadeColors.length];
      return PaintShade(
        id: index,
        company: index % 2 == 0 ? 'Sherwin-Williams' : 'Asian Paints',
        name: 'Offline Shade ${index + 1}',
        shadeCode: 'OL-${1000 + index}',
        rgb: '150,150,150',
        hex: hex,
        lrv: 45,
        finishType: 'Matte',
        usage: 'Interior',
        texture: 'Smooth',
      );
    });

    _wallpapers = List.generate(20, (index) {
      final categories = ['Wood', 'Marble', 'Scandinavian', 'Geometric', 'Luxury'];
      return WallpaperTexture(
        id: index,
        category: categories[index % categories.length],
        name: 'Offline Texture ${index + 1}',
        textureUrl: 'assets/wallpapers/texture_${index + 1}.jpg',
        type: 'Vinyl',
        finish: 'Textured',
      );
    });
  }

  // --- PROJECTS METHODS ---

  Future<void> fetchProjects() async {
    if (_token == null) return;
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/projects'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        _projects = data.map((p) => RoomProject.fromJson(p)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Failed to load projects: $e');
    }
  }

  // --- VISUALIZER STATE MACHINE ---

  void selectPaint(PaintShade paint) {
    _saveStateToUndo();
    _activePaint = paint;
    _activeWallpaper = null; // Colors override wallpapers
    notifyListeners();
  }

  void selectWallpaper(WallpaperTexture wallpaper) {
    _saveStateToUndo();
    _activeWallpaper = wallpaper;
    _activePaint = null; // Wallpapers override colors
    notifyListeners();
  }

  void updateTappedColor(Color color) {
    _saveStateToUndo();
    _visualizerTappedColor = color;
    notifyListeners();
  }

  void resetVisualizer() {
    _saveStateToUndo();
    _activePaint = null;
    _activeWallpaper = null;
    _visualizerTappedColor = Colors.transparent;
    notifyListeners();
  }

  // Undo / Redo logic
  void _saveStateToUndo() {
    _undoStack.add(VisualizerState(
      paint: _activePaint,
      wallpaper: _activeWallpaper,
      tappedColor: _visualizerTappedColor,
    ));
    _redoStack.clear(); // Clear redo when a new action is performed
  }

  void undo() {
    if (_undoStack.isNotEmpty) {
      // Save current state to redo stack
      _redoStack.add(VisualizerState(
        paint: _activePaint,
        wallpaper: _activeWallpaper,
        tappedColor: _visualizerTappedColor,
      ));
      
      final previous = _undoStack.removeLast();
      _activePaint = previous.paint;
      _activeWallpaper = previous.wallpaper;
      _visualizerTappedColor = previous.tappedColor;
      notifyListeners();
    }
  }

  void redo() {
    if (_redoStack.isNotEmpty) {
      _undoStack.add(VisualizerState(
        paint: _activePaint,
        wallpaper: _activeWallpaper,
        tappedColor: _visualizerTappedColor,
      ));

      final next = _redoStack.removeLast();
      _activePaint = next.paint;
      _activeWallpaper = next.wallpaper;
      _visualizerTappedColor = next.tappedColor;
      notifyListeners();
    }
  }

  // Favorites collection
  void toggleFavorite(PaintShade paint) {
    final idx = _favorites.indexWhere((p) => p.shadeCode == paint.shadeCode);
    if (idx >= 0) {
      _favorites.removeAt(idx);
    } else {
      _favorites.add(paint);
    }
    notifyListeners();
  }

  bool isFavorite(PaintShade paint) {
    return _favorites.any((p) => p.shadeCode == paint.shadeCode);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}

class VisualizerState {
  final PaintShade? paint;
  final WallpaperTexture? wallpaper;
  final Color tappedColor;

  VisualizerState({
    required this.paint,
    required this.wallpaper,
    required this.tappedColor,
  });
}
