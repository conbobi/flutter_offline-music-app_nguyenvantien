import 'package:flutter/material.dart';
import 'package:offline_music_player/models/song_model.dart';
import 'package:offline_music_player/providers/playlist_provider.dart';
import 'package:offline_music_player/utils/constants.dart';
import 'package:offline_music_player/utils/duration_formatter.dart';
import 'package:offline_music_player/widgets/album_art.dart';
import 'package:provider/provider.dart';

class SongTile extends StatelessWidget {
  final SongModel song;
  final VoidCallback onTap;
  final bool showOptions;
  final VoidCallback? onRemove;

  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.showOptions = true,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleText =
        song.album != null && song.album!.trim().isNotEmpty
            ? '${song.artist} • ${song.album}'
            : song.artist;

    final durationText = song.duration != null
        ? formatDuration(song.duration!)
        : '';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: AlbumArt(
        song: song,
        size: 52,
      ),
      title: Text(
        song.title,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        subtitleText,
        style: const TextStyle(color: AppColors.subtitle),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (durationText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                durationText,
                style: const TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 12,
                ),
              ),
            ),
          if (onRemove != null)
            IconButton(
              icon: const Icon(
                Icons.remove_circle_outline,
                color: AppColors.subtitle,
              ),
              onPressed: onRemove,
            )
          else if (showOptions)
            IconButton(
              icon: const Icon(
                Icons.more_vert,
                color: AppColors.subtitle,
              ),
              onPressed: () => _showOptionsMenu(context),
            ),
        ],
      ),
      onTap: onTap,
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading:
                    const Icon(Icons.playlist_add, color: AppColors.text),
                title: const Text(
                  'Add to playlist',
                  style: TextStyle(color: AppColors.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showAddToPlaylistSheet(context);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.info_outline, color: AppColors.text),
                title: const Text(
                  'Song info',
                  style: TextStyle(color: AppColors.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showSongInfo(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSongInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(song.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Artist: ${song.artist}'),
              Text('Album: ${song.album ?? 'Unknown'}'),
              Text('Path: ${song.filePath}'),
              Text(
                'Duration: ${song.duration != null ? formatDuration(song.duration!) : 'Unknown'}',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showAddToPlaylistSheet(BuildContext context) {
    final playlistProvider = context.read<PlaylistProvider>();
    final playlists = playlistProvider.playlists;

    if (playlists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No playlists yet. Create one first.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Choose playlist',
                  style:
                      TextStyle(color: AppColors.text, fontSize: 16),
                ),
              ),
              ...playlists.map((p) {
                return ListTile(
                  title: Text(
                    p.name,
                    style:
                        const TextStyle(color: AppColors.text),
                  ),
                  subtitle: Text(
                    '${p.songIds.length} songs',
                    style: const TextStyle(
                      color: AppColors.subtitle,
                    ),
                  ),
                  onTap: () async {
                    await playlistProvider.addSongToPlaylist(
                      p.id,
                      song.id,
                    );
                    if (context.mounted) Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Added to "${p.name}"'),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
