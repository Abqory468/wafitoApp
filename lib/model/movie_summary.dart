import '../model/movie.dart' as movie_model;
import '../model/now_playing.dart' as now_playing_model;
import '../model/popular.dart' as popular_model;
import '../model/top_rated.dart' as top_rated_model;
import '../model/upcoming.dart' as upcoming_model;

/// Unified lightweight movie representation used by UI cards and lists,
/// mapped from the strongly-typed TMDB endpoint models.
class MovieSummary {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final DateTime? releaseDate;
  final List<int> genreIds;
  final String originalLanguage;
  final double popularity;

  const MovieSummary({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    this.releaseDate,
    this.genreIds = const [],
    this.originalLanguage = '',
    this.popularity = 0.0,
  });

  String get releaseYear =>
      releaseDate != null ? releaseDate!.year.toString() : 'TBA';

  factory MovieSummary.fromMovie(movie_model.Result r) => MovieSummary(
        id: r.id,
        title: r.title,
        overview: r.overview,
        posterPath: r.posterPath,
        backdropPath: r.backdropPath,
        voteAverage: r.voteAverage,
        voteCount: r.voteCount,
        releaseDate: r.releaseDate,
        genreIds: r.genreIds,
        originalLanguage: r.originalLanguage,
        popularity: r.popularity,
      );

  factory MovieSummary.fromNowPlaying(now_playing_model.Result r) =>
      MovieSummary(
        id: r.id,
        title: r.title,
        overview: r.overview,
        posterPath: r.posterPath,
        backdropPath: r.backdropPath,
        voteAverage: r.voteAverage,
        voteCount: r.voteCount,
        releaseDate: r.releaseDate,
        genreIds: r.genreIds,
        originalLanguage: r.originalLanguage,
        popularity: r.popularity,
      );

  factory MovieSummary.fromPopular(popular_model.Result r) => MovieSummary(
        id: r.id,
        title: r.title,
        overview: r.overview,
        posterPath: r.posterPath,
        backdropPath: r.backdropPath,
        voteAverage: r.voteAverage,
        voteCount: r.voteCount,
        releaseDate: r.releaseDate,
        genreIds: r.genreIds,
        originalLanguage: r.originalLanguage,
        popularity: r.popularity,
      );

  factory MovieSummary.fromTopRated(top_rated_model.Result r) => MovieSummary(
        id: r.id,
        title: r.title,
        overview: r.overview,
        posterPath: r.posterPath,
        backdropPath: r.backdropPath,
        voteAverage: r.voteAverage,
        voteCount: r.voteCount,
        releaseDate: r.releaseDate,
        genreIds: r.genreIds,
        originalLanguage: r.originalLanguage,
        popularity: r.popularity,
      );

  factory MovieSummary.fromUpcoming(upcoming_model.Result r) => MovieSummary(
        id: r.id,
        title: r.title,
        overview: r.overview,
        posterPath: r.posterPath,
        backdropPath: r.backdropPath,
        voteAverage: r.voteAverage,
        voteCount: r.voteCount,
        releaseDate: r.releaseDate,
        genreIds: r.genreIds,
        originalLanguage: r.originalLanguage,
        popularity: r.popularity,
      );
}
