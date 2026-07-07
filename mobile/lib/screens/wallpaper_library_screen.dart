import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../themes/theme.dart';

class WallpaperLibraryScreen extends StatefulWidget {
  const WallpaperLibraryScreen({super.key});

  @override
  State<WallpaperLibraryScreen> createState() => _WallpaperLibraryScreenState();
}

class _WallpaperLibraryScreenState extends State<WallpaperLibraryScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    final filteredWallpapers = appState.wallpapers.where((wp) {
      final matchesCategory = _selectedCategory == 'All' || wp.category == _selectedCategory;
      final matchesSearch = wp.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    final categories = ['All', 'Modern', 'Luxury', 'Wood', 'Marble', 'Concrete', 'Minimal', 'Scandinavian', 'Kids', 'Vintage', 'Brick', 'Geometric', 'Floral'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallpaper Catalog'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search 5000+ wallpaper textures...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, idx) {
                      final cat = categories[idx];
                      final active = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Chip(
                            backgroundColor: active ? AppTheme.primaryGlow : Colors.white.withOpacity(0.08),
                            labelStyle: TextStyle(color: active ? Colors.black : Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            label: Text(cat),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredWallpapers.isEmpty
              ? const Center(child: Text('No wallpapers found.', style: TextStyle(color: Colors.white60)))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: filteredWallpapers.length,
                  itemBuilder: (context, idx) {
                    final wp = filteredWallpapers[idx];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () {
                          appState.selectWallpaper(wp);
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                                ),
                                child: const Center(
                                  child: Icon(Icons.texture, color: AppTheme.primaryGlow, size: 36),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      wp.name,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${wp.category} • ${wp.finish}',
                                      style: const TextStyle(fontSize: 10, color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
