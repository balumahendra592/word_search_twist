import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../widgets/coin_badge.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sound;
  late bool _music;
  late bool _vibration;

  @override
  void initState() {
    super.initState();
    _sound = GameStorage.isSoundEnabled();
    _music = GameStorage.isMusicEnabled();
    _vibration = GameStorage.isVibrationEnabled();
  }

  Future<void> _setSound(bool v) async {
    await GameStorage.setSoundEnabled(v);
    setState(() => _sound = v);
  }

  Future<void> _setMusic(bool v) async {
    await GameStorage.setMusicEnabled(v);
    setState(() => _music = v);
  }

  Future<void> _setVibration(bool v) async {
    await GameStorage.setVibrationEnabled(v);
    setState(() => _vibration = v);
  }

  Future<void> _resetProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Progress'),
        content: const Text(
          'This will erase all completed levels, stars, and coins. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await GameStorage.resetAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress reset!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [Padding(padding: EdgeInsets.only(right: 12), child: CoinBadge())],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionLabel('Audio'),
          _SettingTile(
            icon: Icons.volume_up_rounded,
            title: 'Sound Effects',
            value: _sound,
            onChanged: _setSound,
          ),
          _SettingTile(
            icon: Icons.music_note_rounded,
            title: 'Background Music',
            value: _music,
            onChanged: _setMusic,
          ),
          const SizedBox(height: 16),
          const _SectionLabel('Feedback'),
          _SettingTile(
            icon: Icons.vibration_rounded,
            title: 'Vibration',
            value: _vibration,
            onChanged: _setVibration,
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Data'),
          const SizedBox(height: 8),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.refresh_rounded, color: Colors.red),
            title: const Text(
              'Reset All Progress',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
            onTap: _resetProgress,
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Word Search Twist v1.0.0',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF7C3AED),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: const Color(0xFF7C3AED)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        value: value,
        activeColor: const Color(0xFF7C3AED),
        onChanged: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
