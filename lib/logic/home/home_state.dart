import 'package:equatable/equatable.dart';

import '../../model/movie.dart';
import '../../model/movie_list.dart';
import '../../model/now_playing.dart';
import '../../model/popular.dart';
import '../../model/top_rated.dart';
import '../../model/upcoming.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final NowPlaying? nowPlaying;
  final Popular? popular;
  final TopRated? topRated;
  final Upcoming? upcoming;
  final Movie? trending;
  final List<Genre> genres;
  final int? selectedGenreId;
  final Movie? discoveredByGenre;
  final bool isDiscoverLoading;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.nowPlaying,
    this.popular,
    this.topRated,
    this.upcoming,
    this.trending,
    this.genres = const [],
    this.selectedGenreId,
    this.discoveredByGenre,
    this.isDiscoverLoading = false,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    NowPlaying? nowPlaying,
    Popular? popular,
    TopRated? topRated,
    Upcoming? upcoming,
    Movie? trending,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenre = false,
    Movie? discoveredByGenre,
    bool clearDiscovered = false,
    bool? isDiscoverLoading,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      trending: trending ?? this.trending,
      genres: genres ?? this.genres,
      selectedGenreId:
          clearSelectedGenre ? null : (selectedGenreId ?? this.selectedGenreId),
      discoveredByGenre: clearDiscovered
          ? null
          : (discoveredByGenre ?? this.discoveredByGenre),
      isDiscoverLoading: isDiscoverLoading ?? this.isDiscoverLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        nowPlaying,
        popular,
        topRated,
        upcoming,
        trending,
        genres,
        selectedGenreId,
        discoveredByGenre,
        isDiscoverLoading,
        errorMessage,
      ];
}
