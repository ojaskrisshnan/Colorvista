import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../themes/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ColorVista AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              appState.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner
              _buildWelcomeBanner(context, appState),
              const SizedBox(height: 24),

              // Visual Scan Mode Selector
              const Text(
                'Start Room Visualization',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              _buildScanGrid(context),
              const SizedBox(height: 28),

              // Quick Access Shortcuts
              const Text(
                'Design Tools',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              _buildToolsList(context),
              const SizedBox(height: 28),

              // Active Projects
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Room Projects',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/projects'),
                    child: const Text('View All', style: TextStyle(color: AppTheme.primaryGlow)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildProjectsSection(context, appState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context, AppState appState) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryGlow.withOpacity(0.2),
            child: Text(
              (appState.userName ?? 'U')[0].toUpperCase(),
              style: const TextStyle(color: AppTheme.primaryGlow, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${appState.userName ?? "User"}!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  'Role: ${(appState.userRole ?? "Customer").toUpperCase()}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _buildScanCard(
          context,
          'Capture Room',
          Icons.camera_alt_outlined,
          Colors.orangeAccent,
          () => Navigator.pushNamed(context, '/camera'),
        ),
        _buildScanCard(
          context,
          'Panorama 360',
          Icons.panorama_horizontal_outlined,
          AppTheme.primaryGlow,
          () => Navigator.pushNamed(context, '/camera'),
        ),
        _buildScanCard(
          context,
          'Live AR mode',
          Icons.vrpano_outlined,
          Colors.purpleAccent,
          () {
            // Live AR simulated scan
            Navigator.pushNamed(context, '/room_viewer');
          },
        ),
        _buildScanCard(
          context,
          'Upload Photo',
          Icons.cloud_upload_outlined,
          Colors.lightGreenAccent,
          () => Navigator.pushNamed(context, '/room_viewer'),
        ),
      ],
    );
  }

  Widget _buildScanCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolsList(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildToolShortcut(context, 'Paint Library', Icons.color_lens, () => Navigator.pushNamed(context, '/paint_library')),
          _buildToolShortcut(context, 'Wallpapers', Icons.wallpaper, () => Navigator.pushNamed(context, '/wallpaper_library')),
          _buildToolShortcut(context, 'Calculator', Icons.calculate_outlined, () => Navigator.pushNamed(context, '/calculator')),
          _buildToolShortcut(context, 'AI Designer', Icons.psychology_outlined, () => Navigator.pushNamed(context, '/ai_designer')),
        ],
      ),
    );
  }

  Widget _buildToolShortcut(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return Container(
      width: 105,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: AppTheme.primaryGlow),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsSection(BuildContext context, AppState appState) {
    if (appState.projects.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30),
        alignment: Alignment.center,
        child: const Text('No projects yet. Tap "Capture Room" to get started.', style: TextStyle(color: Colors.white60)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: appState.projects.length,
      itemBuilder: (context, idx) {
        final project = appState.projects[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.room_preferences, color: AppTheme.primaryGlow),
            title: Text(project.roomName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(project.notes.isEmpty ? 'Tap to view 3D visualization' : project.notes, style: const TextStyle(color: Colors.white70)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              Navigator.pushNamed(context, '/room_viewer');
            },
          ),
        );
      },
    );
  }
}
