import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/wafito_theme.dart';
import '../../logic/home/home_cubit.dart';
import '../../logic/home/home_state.dart';
import '../../model/movie_summary.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/home_shimmer.dart';
import '../widgets/movie_section.dart';
import 'movie_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openDetail(BuildContext context, MovieSummary movie) {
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state.status == HomeStatus.initial ||
                    state.status == HomeStatus.loading) {
                  return const HomeShimmer();
                }

                if (state.status == HomeStatus.error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 52,
                            color: WafitoColors.primary,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Unable to load movies',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.errorMessage ?? 'Please check your connection.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: WafitoColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: () =>
                                context.read<HomeCubit>().loadHome(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final nowPlaying = state.nowPlaying?.results
                        .map(MovieSummary.fromNowPlaying)
                        .toList() ??
                    [];
                final trending = state.trending?.results
                        .map(MovieSummary.fromMovie)
                        .toList() ??
                    [];
                final popular = state.popular?.results
                        .map(MovieSummary.fromPopular)
                        .toList() ??
                    [];
                final topRated = state.topRated?.results
                        .map(MovieSummary.fromTopRated)
                        .toList() ??
                    [];
                final upcoming = state.upcoming?.results
                        .map(MovieSummary.fromUpcoming)
                        .toList() ??
                    [];
                final discovered = state.discoveredByGenre?.results
                        .map(MovieSummary.fromMovie)
                        .toList() ??
                    [];

                return RefreshIndicator(
                  color: WafitoColors.primary,
                  onRefresh: () => context.read<HomeCubit>().loadHome(),
                  child: ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 28),
                    children: [
                      HeroCarousel(
                        movies: nowPlaying,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                      const SizedBox(height: 22),
                      if (state.genres.isNotEmpty) ...[
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: state.genres.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final genre = state.genres[index];
                              final selected =
                                  state.selectedGenreId == genre.id;
                              return FilterChip(
                                label: Text(genre.name),
                                selected: selected,
                                onSelected: (_) => context
                                    .read<HomeCubit>()
                                    .selectGenre(genre.id),
                                selectedColor: WafitoColors.primary,
                                backgroundColor: WafitoColors.surface,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? Colors.white
                                      : WafitoColors.textSecondary,
                                ),
                                side: BorderSide(
                                  color: selected
                                      ? WafitoColors.primary
                                      : WafitoColors.border,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (state.isDiscoverLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: WafitoColors.primary,
                            ),
                          ),
                        )
                      else if (state.selectedGenreId != null &&
                          discovered.isNotEmpty) ...[
                        MovieSection(
                          title: 'Genre Picks',
                          subtitle: 'Curated from TMDB Discover',
                          movies: discovered,
                          onMovieTap: (m) => _openDetail(context, m),
                        ),
                        const SizedBox(height: 22),
                      ],
                      MovieSection(
                        title: 'Trending Today',
                        subtitle: 'What everyone is watching',
                        movies: trending,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                      const SizedBox(height: 22),
                      MovieSection(
                        title: 'Popular Movies',
                        subtitle: 'Crowd favorites right now',
                        movies: popular,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                      const SizedBox(height: 22),
                      MovieSection(
                        title: 'Top Rated',
                        subtitle: 'All-time critical acclaim',
                        movies: topRated,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                      const SizedBox(height: 22),
                      MovieSection(
                        title: 'Upcoming',
                        subtitle: 'Coming soon to theaters',
                        movies: upcoming,
                        onMovieTap: (m) => _openDetail(context, m),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [WafitoColors.primary, WafitoColors.secondary],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.movie_filter_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Wafito',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Watch Film Together',
                style: TextStyle(
                  fontSize: 11.5,
                  color: WafitoColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
