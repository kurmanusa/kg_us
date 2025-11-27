import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _followNotifications = true;
  bool _likeNotifications = true;
  bool _commentNotifications = true;
  bool _soundEnabled = true;
  bool _groupNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _followNotifications = prefs.getBool('notif_follow') ?? true;
      _likeNotifications = prefs.getBool('notif_like') ?? true;
      _commentNotifications = prefs.getBool('notif_comment') ?? true;
      _soundEnabled = prefs.getBool('notif_sound') ?? true;
      _groupNotifications = prefs.getBool('notif_group') ?? true;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          Text(
            'Notification Types',
            style: AppTextStyles.title(context),
          ),
          const SizedBox(height: AppSpacing.medium),
          SwitchListTile(
            title: const Text('New followers'),
            value: _followNotifications,
            onChanged: (value) {
              setState(() {
                _followNotifications = value;
              });
              _saveSetting('notif_follow', value);
            },
          ),
          SwitchListTile(
            title: const Text('Post likes'),
            value: _likeNotifications,
            onChanged: (value) {
              setState(() {
                _likeNotifications = value;
              });
              _saveSetting('notif_like', value);
            },
          ),
          SwitchListTile(
            title: const Text('Comments'),
            value: _commentNotifications,
            onChanged: (value) {
              setState(() {
                _commentNotifications = value;
              });
              _saveSetting('notif_comment', value);
            },
          ),
          const Divider(height: AppSpacing.xxl),
          Text(
            'Preferences',
            style: AppTextStyles.title(context),
          ),
          const SizedBox(height: AppSpacing.medium),
          SwitchListTile(
            title: const Text('Sound'),
            value: _soundEnabled,
            onChanged: (value) {
              setState(() {
                _soundEnabled = value;
              });
              _saveSetting('notif_sound', value);
            },
          ),
          SwitchListTile(
            title: const Text('Group notifications'),
            subtitle: const Text('Combine similar notifications'),
            value: _groupNotifications,
            onChanged: (value) {
              setState(() {
                _groupNotifications = value;
              });
              _saveSetting('notif_group', value);
            },
          ),
        ],
      ),
    );
  }
}

