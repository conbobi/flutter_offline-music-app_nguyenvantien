import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:offline_music_player/providers/audio_provider.dart';
import 'package:offline_music_player/utils/constants.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioProvider>();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Icon(
                Icons.shuffle,
                color: provider.isShuffleEnabled
                    ? AppColors.primary
                    : AppColors.subtitle,
              ),
              onPressed: () {
                provider.toggleShuffle();
              },
            ),
            const SizedBox(width: 40),
            _buildRepeatButton(provider),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(
                Icons.skip_previous,
                color: AppColors.text,
                size: 40,
              ),
              onPressed: () {
                provider.previous();
              },
            ),
            StreamBuilder<bool>(
              stream: provider.playingStream,
              builder: (context, snapshot) {
                final isPlaying = snapshot.data ?? false;
                return Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: () {
                      provider.playPause();
                    },
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.skip_next,
                color: AppColors.text,
                size: 40,
              ),
              onPressed: () {
                provider.next();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRepeatButton(AudioProvider provider) {
    IconData icon;
    Color color;

    switch (provider.loopMode) {
      case LoopMode.off:
        icon = Icons.repeat;
        color = AppColors.subtitle;
        break;
      case LoopMode.all:
        icon = Icons.repeat;
        color = AppColors.primary;
        break;
      case LoopMode.one:
        icon = Icons.repeat_one;
        color = AppColors.primary;
        break;
    }

    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: () {
        provider.toggleRepeat();
      },
    );
  }
}
