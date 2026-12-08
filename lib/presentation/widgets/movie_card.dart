import 'package:flutter/material.dart';

import '../../core/constants/tmdb_constants.dart';
import '../../core/theme/wafito_theme.dart';
import '../../model/movie_summary.dart';
import 'poster_image.dart';

class MovieCard extends StatelessWidget {
  final MovieSummary movie;
  final VoidCallback onTap;
  final double width;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 136,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                WafitoNetworkImage(
                  imageUrl: TmdbConstants.posterUrl(movie.posterPath),
                  width: width,
                  height: width * 1.48,
                  borderRadius: BorderRadius.circular(16),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: WafitoColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: WafitoColors.accentGold,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          movie.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: WafitoColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: WafitoColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              movie.releaseYear,
              style: const TextStyle(
                fontSize: 11.5,
                color: WafitoColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
