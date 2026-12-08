import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/wafito_theme.dart';

class WafitoNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const WafitoNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageUrl.isEmpty) {
      child = Container(
        width: width,
        height: height,
        color: WafitoColors.surfaceLight,
        child: const Center(
          child: Icon(
            Icons.movie_creation_outlined,
            color: WafitoColors.textSecondary,
            size: 32,
          ),
        ),
      );
    } else {
      child = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: WafitoColors.surface,
          highlightColor: WafitoColors.surfaceLight,
          child: Container(
            width: width,
            height: height,
            color: WafitoColors.surface,
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: width,
          height: height,
          color: WafitoColors.surfaceLight,
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: WafitoColors.textSecondary,
              size: 28,
            ),
          ),
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}
