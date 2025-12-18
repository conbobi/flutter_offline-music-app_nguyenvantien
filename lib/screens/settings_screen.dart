import 'package:flutter/material.dart';
import 'package:offline_music_player/providers/audio_provider.dart';
import 'package:offline_music_player/providers/theme_provider.dart';
import 'package:offline_music_player/utils/constants.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final audioProvider = context.watch<AudioProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text(
              'Dark theme',
              style: TextStyle(color: AppColors.text),
            ),
            value: themeProvider.isDark,
            onChanged: (_) => themeProvider.toggleTheme(),
          ),
          const Divider(),
          ListTile(
            title: const Text(
              'Volume',
              style: TextStyle(color: AppColors.text),
            ),
            subtitle: Slider(
              value: audioProvider.volume,
              min: 0.0,
              max: 1.0,
              onChanged: audioProvider.setVolume,
            ),
          ),
          ListTile(
            title: const Text(
              'Playback speed',
              style: TextStyle(color: AppColors.text),
            ),
            subtitle: Wrap(
              spacing: 8,
              children: [0.75, 1.0, 1.25, 1.5, 2.0].map((s) {
                final selected = audioProvider.speed == s;
                return ChoiceChip(
                  label: Text('${s}x'),
                  selected: selected,
                  onSelected: (_) => audioProvider.setSpeed(s),
                );
              }).toList(),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text(
              'Clear recently played',
              style: TextStyle(color: AppColors.text),
            ),
            trailing: const Icon(
              Icons.delete_outline,
              color: AppColors.subtitle,
            ),
            onTap: () async {
              await context.read<AudioProvider>().clearRecentlyPlayed();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cleared recently played')),
                );
              }
            },
          ),
          const ListTile(
            title: Text('About', style: TextStyle(color: AppColors.text)),
            subtitle: Text(
              'Simple offline music player',
              style: TextStyle(color: AppColors.subtitle),
            ),
          ),
        ],
      ),
    );
  }
}
