import 'package:flutter/material.dart';
import 'package:offline_music_player/models/playback_state_model.dart';
import 'package:offline_music_player/models/song_model.dart';
import 'package:offline_music_player/providers/audio_provider.dart';
import 'package:offline_music_player/utils/constants.dart';
import 'package:offline_music_player/widgets/player_controls.dart';
import 'package:offline_music_player/widgets/progress_bar.dart';
import 'package:provider/provider.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<AudioProvider>(
          builder: (context, provider, _) {
            final song = provider.currentSong;

            if (song == null) {
              return const Center(
                child: Text(
                  'No song playing',
                  style: TextStyle(color: AppColors.text),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        _buildTopBar(context),
                        const SizedBox(height: 16),
                        _buildAlbumArt(song, constraints.maxWidth),
                        const SizedBox(height: 24),
                        _buildSongInfo(song),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: StreamBuilder<PlaybackState>(
                            stream: provider.playbackStateStream,
                            builder: (context, snapshot) {
                              final state = snapshot.data;
                              return ProgressBar(
                                position:
                                    state?.position ?? Duration.zero,
                                duration:
                                    state?.duration ?? Duration.zero,
                                onSeek: provider.seek,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        const PlayerControls(),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: _buildVolume(provider),
                        ),
                        const SizedBox(height: 12),
                        _buildSpeed(provider),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ===== TOP BAR =====
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.text,
              size: 32,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'happy listening',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ===== ALBUM ART =====
  Widget _buildAlbumArt(SongModel song, double maxWidth) {
    final size = maxWidth * 0.7;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: size,
          height: size,
          color: AppColors.card,
          child: song.artwork != null
              ? Image.memory(
                  song.artwork!,
                  fit: BoxFit.cover,
                )
              : const Icon(
                  Icons.music_note_rounded,
                  size: 96,
                  color: AppColors.subtitle,
                ),
        ),
      ),
    );
  }

  // ===== SONG INFO =====
  Widget _buildSongInfo(SongModel song) {
    final album =
        (song.album == null || song.album!.isEmpty)
            ? 'Unknown album'
            : song.album!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            song.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            song.artist,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.subtitle,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            album,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.subtitle,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ===== VOLUME =====
  Widget _buildVolume(AudioProvider provider) {
    return Row(
      children: [
        const Icon(Icons.volume_down_rounded,
            color: AppColors.subtitle),
        Expanded(
          child: Slider(
            value: provider.volume,
            min: 0,
            max: 1,
            onChanged: provider.setVolume,
          ),
        ),
        const Icon(Icons.volume_up_rounded,
            color: AppColors.subtitle),
      ],
    );
  }

  // ===== SPEED =====
  Widget _buildSpeed(AudioProvider provider) {
    const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

    return PopupMenuButton<double>(
      color: AppColors.card,
      onSelected: provider.setSpeed,
      itemBuilder: (context) => speeds
          .map(
            (s) => PopupMenuItem(
              value: s,
              child: Text(
                '${s}x',
                style: const TextStyle(color: AppColors.text),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed,
                color: AppColors.subtitle, size: 18),
            const SizedBox(width: 8),
            Text(
              '${provider.speed}x',
              style: const TextStyle(color: AppColors.text),
            ),
          ],
        ),
      ),
    );
  }
}
