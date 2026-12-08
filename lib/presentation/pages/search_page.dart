import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/wafito_theme.dart';
import '../../logic/search/search_bloc.dart';
import '../../logic/search/search_event.dart';
import '../../logic/search/search_state.dart';
import '../../model/movie_summary.dart';
import '../widgets/movie_card.dart';
import 'movie_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<SearchBloc>().add(SearchQueryChanged(value));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              'Search Movies',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              style: const TextStyle(color: WafitoColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search titles, franchises, classics...',
                hintStyle: const TextStyle(color: WafitoColors.textSecondary),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: WafitoColors.textSecondary,
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: WafitoColors.textSecondary,
                      ),
                      onPressed: () {
                        _controller.clear();
                        context.read<SearchBloc>().add(const SearchClear());
                      },
                    );
                  },
                ),
                filled: true,
                fillColor: WafitoColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: WafitoColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: WafitoColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: WafitoColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                switch (state.status) {
                  case SearchStatus.initial:
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_movies_outlined,
                            size: 56,
                            color: WafitoColors.textSecondary,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Find a film to watch together',
                            style: TextStyle(
                              fontSize: 15,
                              color: WafitoColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  case SearchStatus.loading:
                    return const Center(
                      child: CircularProgressIndicator(
                        color: WafitoColors.primary,
                      ),
                    );
                  case SearchStatus.empty:
                    return Center(
                      child: Text(
                        'No movies found for "${state.query}"',
                        style: const TextStyle(
                          color: WafitoColors.textSecondary,
                        ),
                      ),
                    );
                  case SearchStatus.error:
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          state.errorMessage ?? 'Search failed.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: WafitoColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  case SearchStatus.loaded:
                    final movies =
                        state.results.map(MovieSummary.fromMovie).toList();
                    return Column(
                      children: [
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.56,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: movies.length,
                            itemBuilder: (context, index) {
                              final movie = movies[index];
                              return LayoutBuilder(
                                builder: (context, constraints) => MovieCard(
                                  movie: movie,
                                  width: constraints.maxWidth,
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
                                ),
                              );
                            },
                          ),
                        ),
                        if (state.hasMore)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12, top: 4),
                            child: state.isLoadingMore
                                ? const CircularProgressIndicator(
                                    color: WafitoColors.primary,
                                  )
                                : TextButton(
                                    onPressed: () => context
                                        .read<SearchBloc>()
                                        .add(const SearchLoadMore()),
                                    child: const Text('Load More'),
                                  ),
                          ),
                      ],
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
