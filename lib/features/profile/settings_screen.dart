import 'package:flutter/material.dart';
import '../../common/services/theme_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeMode _currentThemeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final themeMode = await ThemeService.instance.getThemeMode();
    if (mounted) {
      setState(() {
        _currentThemeMode = themeMode;
      });
    }
  }

  Future<void> _updateThemeMode(ThemeMode mode) async {
    setState(() {
      _currentThemeMode = mode;
    });
    await ThemeService.instance.setThemeMode(mode);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Theme updated. Restart app to see changes.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          Text(
            'Appearance',
            style: AppTextStyles.title(context),
          ),
          const SizedBox(height: AppSpacing.medium),
          RadioListTile<ThemeMode>(
            title: const Text('Light'),
            value: ThemeMode.light,
            groupValue: _currentThemeMode,
            onChanged: (value) {
              if (value != null) {
                _updateThemeMode(value);
              }
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark'),
            value: ThemeMode.dark,
            groupValue: _currentThemeMode,
            onChanged: (value) {
              if (value != null) {
                _updateThemeMode(value);
              }
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('System'),
            value: ThemeMode.system,
            groupValue: _currentThemeMode,
            onChanged: (value) {
              if (value != null) {
                _updateThemeMode(value);
              }
            },
          ),
        ],
      ),
    );
  }
}

