import 'package:flutter/material.dart';
import '../models/region.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  final Region currentRegion;
  final String currentTheme;

  const SettingsScreen({
    super.key,
    required this.currentRegion,
    required this.currentTheme,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Region _selectedRegion;
  late String _selectedTheme;
  final List<String> _themes = ['Standard', 'Light', 'Dark'];

  @override
  void initState() {
    super.initState();
    _selectedRegion = widget.currentRegion;
    _selectedTheme = widget.currentTheme;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildSectionHeader('General'),
          _buildRegionSetting(),
          const Divider(height: 1),
          _buildThemeSetting(),
          const Divider(height: 32),
          _buildSectionHeader('About'),
          _buildAboutTile(),
          _buildVersionTile(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildRegionSetting() {
    return ListTile(
      leading: const Icon(Icons.public, color: Colors.blue),
      title: const Text('Region'),
      subtitle: Text(_selectedRegion.name),
      trailing: Text(
        _selectedRegion.flagEmoji,
        style: const TextStyle(fontSize: 24),
      ),
      onTap: _showRegionPicker,
    );
  }

  Widget _buildThemeSetting() {
    return ListTile(
      leading: const Icon(Icons.color_lens, color: Colors.blue),
      title: const Text('Map Theme'),
      subtitle: Text(_selectedTheme),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: _showThemePicker,
    );
  }

  Widget _buildAboutTile() {
    return ListTile(
      leading: const Icon(Icons.info_outline, color: Colors.blue),
      title: const Text('About NaviJam'),
      subtitle: const Text('Traffic Watcher App'),
      onTap: () {
        showAboutDialog(
          context: context,
          applicationName: 'NaviJam',
          applicationVersion: '1.0.0',
          applicationIcon:
              const Icon(Icons.traffic, size: 48, color: Colors.blue),
          children: [
            const Text(
                'A traffic monitoring app that helps you avoid heavy traffic.'),
            const SizedBox(height: 16),
            const Text('Features:'),
            const Text('• 100km radius traffic detection'),
            const Text('• Alternative route suggestions'),
            const Text('• Real-time traffic updates'),
          ],
        );
      },
    );
  }

  Widget _buildVersionTile() {
    return const ListTile(
      leading: Icon(Icons.code, color: Colors.blue),
      title: Text('Version'),
      subtitle: Text('1.0.0'),
    );
  }

  Future<void> _showRegionPicker() async {
    final selectedRegion = await showModalBottomSheet<Region>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Select Region',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: Region.predefinedRegions.length,
                  itemBuilder: (context, index) {
                    final region = Region.predefinedRegions[index];
                    final isSelected = region.id == _selectedRegion.id;

                    return ListTile(
                      leading: Text(
                        region.flagEmoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                      title: Text(
                        region.name,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(region.countryCode),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.blue)
                          : null,
                      onTap: () {
                        Navigator.of(context).pop(region);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );

    if (selectedRegion != null && selectedRegion.id != _selectedRegion.id) {
      setState(() {
        _selectedRegion = selectedRegion;
      });

      await _saveRegion(selectedRegion);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Region changed to ${selectedRegion.name}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _showThemePicker() async {
    final selectedTheme = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Map Theme',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ..._themes.map((theme) {
              final isSelected = theme == _selectedTheme;
              return ListTile(
                title: Text(
                  theme,
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: Colors.blue)
                    : null,
                onTap: () {
                  Navigator.of(context).pop(theme);
                },
              );
            }),
          ],
        ),
      ),
    );

    if (selectedTheme != null && selectedTheme != _selectedTheme) {
      setState(() {
        _selectedTheme = selectedTheme;
      });

      final storage = await StorageService.getInstance();
      await storage.saveMapTheme(selectedTheme);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Map theme changed to $selectedTheme'),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop({'theme': selectedTheme});
      }
    }
  }

  Future<void> _saveRegion(Region region) async {
    final storage = await StorageService.getInstance();
    await storage.saveSelectedRegion(region);

    // After setting a new region or theme, we want the calling screen to refresh
    if (mounted) {
      Navigator.of(context).pop({'region': region});
    }
  }
}
