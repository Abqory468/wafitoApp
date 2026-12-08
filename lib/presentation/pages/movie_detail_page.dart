import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/tmdb_constants.dart';
import '../../core/theme/wafito_theme.dart';
import '../../data/repositories/tmdb_repository.dart';
import '../../logic/movie_detail/movie_detail_cubit.dart';
import '../../logic/movie_detail/movie_detail_state.dart';
import '../../logic/watchlist/watchlist_cubit.dart';
import '../../model/movie_details.dart';
import '../../model/movie_summary.dart';
import '../../model/movie_videos.dart' as videos_model;
import '../widgets/movie_section.dart';
import '../widgets/poster_image.dart';

class MovieDetailPage extends StatelessWidget {
  final int movieId;
  final String? initialTitle;
  final String? initialPosterPath;

  const MovieDetailPage({
    super.key,
    required this.movieId,
    this.initialTitle,
    this.initialPosterPath,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MovieDetailCubit(context.read<TmdbRepository>())..loadMovieDetail(movieId),
      child: _MovieDetailView(
        movieId: movieId,
        initialTitle: initialTitle,
        initialPosterPath: initialPosterPath,
      ),
    );
  }
}

class _MovieDetailView extends StatelessWidget {
  final int movieId;
  final String? initialTitle;
  final String? initialPosterPath;

  const _MovieDetailView({
    required this.movieId,
    this.initialTitle,
    this.initialPosterPath,
  });

  String _formatRuntime(int minutes) {
    if (minutes <= 0) return 'N/A';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  Future<void> _openVideo(BuildContext context, videos_model.Result video) async {
    if (video.site.toLowerCase() != 'youtube' || video.key.isEmpty) return;
    final uri = Uri.parse(TmdbConstants.youtubeWatchUrl(video.key));
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open video player')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.status == MovieDetailStatus.loading ||
              state.status == MovieDetailStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: WafitoColors.primary),
            );
          }

          if (state.status == MovieDetailStatus.error || state.details == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: WafitoColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Failed to load movie details.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: WafitoColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context
                          .read<MovieDetailCubit>()
                          .loadMovieDetail(movieId),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final details = state.details!;
          final summary = MovieSummary(
            id: details.id,
            title: details.title,
            overview: details.overview,
            posterPath: details.posterPath,
            backdropPath: details.backdropPath,
            voteAverage: details.voteAverage,
            voteCount: details.voteCount,
            releaseDate: details.releaseDate,
            genreIds: details.genres.map((g) => g.id).toList(),
            originalLanguage: details.originalLanguage,
            popularity: details.popularity,
          );

          final videos = state.videos?.results
                  .where((v) => v.site.toLowerCase() == 'youtube')
                  .toList() ??
              [];
          final cast = state.credits?.cast ?? [];
          final backdrops = state.images?.backdrops ?? [];
          final recommendations =
              state.recommendations?.results.map(MovieSummary.fromMovie).toList() ??
                  [];
          final similar =
              state.similar?.results.map(MovieSummary.fromMovie).toList() ?? [];

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: WafitoColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      WafitoNetworkImage(
                        imageUrl: TmdbConstants.backdropUrl(
                          details.backdropPath ?? details.posterPath,
                          size: 'w1280',
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              WafitoColors.background.withValues(alpha: 0.65),
                              WafitoColors.background,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  BlocBuilder<WatchlistCubit, List<MovieSummary>>(
                    builder: (context, watchlist) {
                      final isSaved = watchlist.any((m) => m.id == details.id);
                      return IconButton(
                        tooltip: isSaved
                            ? 'Remove from Watch Party'
                            : 'Add to Watch Party',
                        onPressed: () {
                          context.read<WatchlistCubit>().toggleMovie(summary);
                        },
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                          color: isSaved
                              ? WafitoColors.primary
                              : WafitoColors.textPrimary,
                        ),
                      );
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderRow(details),
                      const SizedBox(height: 18),
                      _buildWatchPartyButton(context, summary),
                      if (details.genres.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: details.genres
                              .map(
                                (g) => Chip(
                                  label: Text(
                                    g.name,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: WafitoColors.surfaceLight,
                                  side: const BorderSide(
                                    color: WafitoColors.border,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if ((details.tagline ?? '').isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          '"${details.tagline}"',
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: WafitoColors.accentGold,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Text(
                        'Synopsis',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        details.overview.isNotEmpty
                            ? details.overview
                            : 'No synopsis available.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: WafitoColors.textSecondary,
                        ),
                      ),
                      if (videos.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        const Text(
                          'Trailers & Videos',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 136,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: videos.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final video = videos[index];
                              return GestureDetector(
                                onTap: () => _openVideo(context, video),
                                child: SizedBox(
                                  width: 210,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          WafitoNetworkImage(
                                            imageUrl:
                                                TmdbConstants.youtubeThumbnail(
                                              video.key,
                                            ),
                                            width: 210,
                                            height: 108,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: WafitoColors.primary
                                                  .withValues(alpha: 0.9),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.play_arrow_rounded,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        video.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      if (cast.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        const Text(
                          'Top Cast',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 150,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: cast.take(15).length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final member = cast[index];
                              return SizedBox(
                                width: 90,
                                child: Column(
                                  children: [
                                    WafitoNetworkImage(
                                      imageUrl: TmdbConstants.profileUrl(
                                        member.profilePath,
                                      ),
                                      width: 78,
                                      height: 78,
                                      borderRadius: BorderRadius.circular(39),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      member.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      member.character,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: WafitoColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      if (backdrops.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text(
                          'Gallery',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 115,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: backdrops.take(10).length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final img = backdrops[index];
                              return WafitoNetworkImage(
                                imageUrl: TmdbConstants.backdropUrl(
                                  img.filePath,
                                  size: 'w500',
                                ),
                                width: 190,
                                height: 115,
                                borderRadius: BorderRadius.circular(14),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (recommendations.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: MovieSection(
                      title: 'Recommended For You',
                      movies: recommendations,
                      onMovieTap: (m) => _navigateToDetail(context, m),
                    ),
                  ),
                ),
              if (similar.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 36),
                    child: MovieSection(
                      title: 'Similar Movies',
                      movies: similar,
                      onMovieTap: (m) => _navigateToDetail(context, m),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderRow(MovieDetails details) {
    final year =
        details.releaseDate != null ? details.releaseDate!.year.toString() : 'TBA';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        WafitoNetworkImage(
          imageUrl: TmdbConstants.posterUrl(details.posterPath),
          width: 105,
          height: 155,
          borderRadius: BorderRadius.circular(16),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: WafitoColors.accentGold,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${details.voteAverage.toStringAsFixed(1)} (${details.voteCount})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '• $year',
                    style: const TextStyle(
                      fontSize: 13,
                      color: WafitoColors.textSecondary,
                    ),
                  ),
                  Text(
                    '• ${_formatRuntime(details.runtime)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: WafitoColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Status: ${details.status}',
                style: const TextStyle(
                  fontSize: 12,
                  color: WafitoColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWatchPartyButton(BuildContext context, MovieSummary summary) {
    return BlocBuilder<WatchlistCubit, List<MovieSummary>>(
      builder: (context, watchlist) {
        final isSaved = watchlist.any((m) => m.id == summary.id);
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: isSaved
                  ? WafitoColors.surfaceLight
                  : WafitoColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              context.read<WatchlistCubit>().toggleMovie(summary);
            },
            icon: Icon(
              isSaved ? Icons.check_rounded : Icons.group_add_rounded,
            ),
            label: Text(
              isSaved ? 'In Watch Party Queue' : 'Add to Watch Party',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      },
    );
  }

  void _navigateToDetail(BuildContext context, MovieSummary movie) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailPage(
          movieId: movie.id,
          initialTitle: movie.title,
          initialPosterPath: movie.posterPath,
        ),
      ),
    );
  }
}
