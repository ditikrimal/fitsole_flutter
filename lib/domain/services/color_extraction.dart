import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorExtractionService {
  static Future<Map<String, Color>> getDominantAndSecondaryColors(
      String imageUrl) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedDominantColor = prefs.getInt('${imageUrl}_dominant');
    final cachedSecondaryColor = prefs.getInt('${imageUrl}_secondary');

    if (cachedDominantColor != null && cachedSecondaryColor != null) {
      return {
        'dominant': Color(cachedDominantColor),
        'secondary': Color(cachedSecondaryColor),
      };
    }

    final paletteGenerator = await PaletteGenerator.fromImageProvider(
      NetworkImage(imageUrl),
      size: const Size(200, 200), // Size of the image for color extraction
      maximumColorCount: 10, // Maximum number of colors to extract
    );

    final dominantColor = paletteGenerator.dominantColor?.color ?? Colors.grey;
    final secondaryColor = (paletteGenerator.colors.length > 1
            ? paletteGenerator.colors.elementAt(1)
            : dominantColor) ??
        Colors.grey;

    await prefs.setInt('${imageUrl}_dominant', dominantColor.value);
    await prefs.setInt('${imageUrl}_secondary', secondaryColor.value);

    return {
      'dominant': dominantColor,
      'secondary': secondaryColor,
    };
  }

  static Future<Map<String, Map<String, Color>>> batchExtractColors(
      List<String> imageUrls) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, Map<String, Color>> colors = {};

    for (String url in imageUrls) {
      final cachedDominantColor = prefs.getInt('${url}_dominant');
      final cachedSecondaryColor = prefs.getInt('${url}_secondary');

      if (cachedDominantColor != null && cachedSecondaryColor != null) {
        colors[url] = {
          'dominant': Color(cachedDominantColor),
          'secondary': Color(cachedSecondaryColor),
        };
      } else {
        final paletteGenerator = await PaletteGenerator.fromImageProvider(
          NetworkImage(url),
          size: const Size(200, 200),
          maximumColorCount: 10,
        );

        final dominantColor =
            paletteGenerator.dominantColor?.color ?? Colors.grey;
        final secondaryColor = (paletteGenerator.colors.length > 1
                ? paletteGenerator.colors.elementAt(1)
                : dominantColor) ??
            Colors.grey;

        colors[url] = {
          'dominant': dominantColor,
          'secondary': secondaryColor,
        };

        await prefs.setInt('${url}_dominant', dominantColor.value);
        await prefs.setInt('${url}_secondary', secondaryColor.value);
      }
    }

    return colors;
  }
}
