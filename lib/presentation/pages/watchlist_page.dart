import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/tmdb_constants.dart';
import '../../core/theme/wafito_theme.dart';
import '../../logic/watchlist/watchlist_cubit.dart';
import '../../model/movie_summary.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_page.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              'Watch Party',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Movies queued to watch together',
              style: TextStyle(
                fontSize: 13,
                color: WafitoColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<WatchlistCubit, List<MovieSummary>>(
              builder: (context, movies) {
                if (movies.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmarks_outlined,
                            size: 56,
                            color: WafitoColors.textSecondary,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Your Watch Party queue is empty',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Open any movie and tap "Add to Watch Party" to save it here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: WafitoColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: movies.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MovieDetailPage(
                                movieId: movie.id,
                                initialTitle: movie.title,
                                initialPosterPath: movie.posterPath,
                              ),
                            ),
                          );
                        },
                        leading: WafitoNetworkImage(
                          imageUrl: TmdbConstants.posterUrl(movie.posterPath),
                          width: 52,
                          height: 76,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        title: Text(
                          movie.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: WafitoColors.accentGold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${movie.voteAverage.toStringAsFixed(1)} • ${movie.releaseYear}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: WafitoColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: WafitoColors.textSecondary,
                          ),
                          onPressed: () => context
                              .read<WatchlistCubit>()
                              .removeMovie(movie.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
