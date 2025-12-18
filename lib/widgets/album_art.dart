import 'package:flutter/material.dart';
import 'package:offline_music_player/models/song_model.dart';

class AlbumArt extends StatelessWidget {
  final SongModel? song;
  final double size;

  const AlbumArt({
    super.key,
    required this.song,
    this.size = 300,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _buildArtwork(),
      ),
    );
  }

  Widget _buildArtwork() {
    // Hiện tại không đọc embedded artwork
    // => luôn dùng ảnh mặc định (ổn định, không crash)
    return Image.asset(
      'assets/images/default_album_art.jpg',
      fit: BoxFit.cover,
    );
  }
}
