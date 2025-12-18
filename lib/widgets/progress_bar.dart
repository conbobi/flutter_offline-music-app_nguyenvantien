import 'package:flutter/material.dart';
import 'package:offline_music_player/utils/constants.dart';
import 'package:offline_music_player/utils/duration_formatter.dart';

class ProgressBar extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final Function(Duration) onSeek;

  const ProgressBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final max = duration.inMilliseconds.toDouble();
    final value = position.inMilliseconds.clamp(0, max).toDouble();

    return Column(
      children: [
        SliderTheme(
          data: const SliderThemeData(
            trackHeight: 3,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.card,
            thumbColor: Colors.white,
            overlayColor: AppColors.primary,
          ),
          child: Slider(
            value: max == 0 ? 0 : value,
            min: 0.0,
            max: max == 0 ? 1 : max,
            onChanged: (newValue) {
              onSeek(Duration(milliseconds: newValue.toInt()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(position),
                style: const TextStyle(color: AppColors.subtitle, fontSize: 12),
              ),
              Text(
                formatDuration(duration),
                style: const TextStyle(color: AppColors.subtitle, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
