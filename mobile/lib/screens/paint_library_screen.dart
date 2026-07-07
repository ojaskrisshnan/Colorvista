import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../themes/theme.dart';

class PaintLibraryScreen extends StatefulWidget {
  const PaintLibraryScreen({super.key});

  @override
  State<PaintLibraryScreen> createState() => _PaintLibraryScreenState();
}

class _PaintLibraryScreenState extends State<PaintLibraryScreen> {
  String _selectedBrand = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    // Filter colors locally for speed and offline-first usage
    final filteredColors = appState.colors.where((color) {
      final matchesBrand = _selectedBrand == 'All' || color.company == _selectedBrand;
      final matchesSearch = color.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          color.shadeCode.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          color.hex.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesBrand && matchesSearch;
    }).toList();

    // Available brands list
    final brands = ['All', 'Asian Paints', 'Berger Paints', 'Dulux', 'Nerolac', 'Sherwin-Williams', 'Benjamin Moore', 'Behr', 'Jotun'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paint Library'),
      ),
      body: Column(
        children: [
          // Search & Filter Panel
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search 1000+ shades (name, hex, code)...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                const SizedBox(height: 12),

                // Brand Selector Horizontal List
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: brands.length,
                    itemBuilder: (context, idx) {
                      final brand = brands[idx];
                      final active = _selectedBrand == brand;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedBrand = brand),
                          child: Chip(
                            backgroundColor: active ? AppTheme.primaryGlow : Colors.white.withOpacity(0.08),
                            labelStyle: TextStyle(color: active ? Colors.black : Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            label: Text(brand),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Paint Colors Grid
          Expanded(
            child: filteredColors.isEmpty
              ? const Center(child: Text('No paint shades match your filters.', style: TextStyle(color: Colors.white60)))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: filteredColors.length,
                  itemBuilder: (context, idx) {
                    final color = filteredColors[idx];
                    final hexColor = Color(int.parse('FF${color.hex.replaceFirst('#', '')}', radix: 16));
                    
                    return Card(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () {
                          appState.selectPaint(color);
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Color block
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: hexColor,
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                                ),
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: IconButton(
                                    icon: Icon(
                                      appState.isFavorite(color) ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () => appState.toggleFavorite(color),
                                  ),
                                ),
                              ),
                            ),
                            // Details
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      color.name,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${color.company} • LRV ${color.lrv}',
                                          style: const TextStyle(fontSize: 9, color: Colors.white70),
                                        ),
                                        Text(
                                          color.shadeCode,
                                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryGlow),
                                        ),
                                      ],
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
