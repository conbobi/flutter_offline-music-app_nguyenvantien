import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

class ColorExtractor {
  Future<Color> getDominantColor(ImageProvider imageProvider) async {
    final palette = await PaletteGenerator.fromImageProvider(imageProvider);
    return palette.dominantColor?.color ?? Colors.black;
  }
}
