import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CachedImageService {
  static Widget loadImage(String url,
      {BoxFit fit = BoxFit.cover,
      double? width,
      double? height,
      Widget? placeholder,
      Widget? errorWidget}) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      placeholder: (context, url) =>
          placeholder ?? _buildShimmerPlaceholder(width, height),
      errorWidget: (context, url, error) =>
          errorWidget ?? Icon(Icons.error, color: Colors.red),
    );
  }

  static Widget _buildShimmerPlaceholder(double? width, double? height) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
          // width: 100.0, // Default width
          // height: 50.0, // Default height
          // decoration: BoxDecoration(
          //   color: Colors.grey[300],
          //   borderRadius: BorderRadius.circular(120),
          // ),
          ),
    );
  }
}
