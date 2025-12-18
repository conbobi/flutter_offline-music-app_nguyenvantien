import 'package:flutter/material.dart';
import 'package:offline_music_player/models/playlist_model.dart';
import 'package:offline_music_player/utils/constants.dart';

class PlaylistCard extends StatelessWidget {
  final PlaylistModel playlist;
  final VoidCallback onTap;

  const PlaylistCard({super.key, required this.playlist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          playlist.name,
          style: const TextStyle(color: AppColors.text),
        ),
        subtitle: Text(
          '${playlist.songIds.length} songs',
          style: const TextStyle(color: AppColors.subtitle),
        ),
        onTap: onTap,
      ),
    );
  }
}
