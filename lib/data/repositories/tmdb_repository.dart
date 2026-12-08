import '../../core/network/tmdb_client.dart';
import '../../model/movie.dart';
import '../../model/movie_credits.dart';
import '../../model/movie_details.dart';
import '../../model/movie_images.dart';
import '../../model/movie_list.dart';
import '../../model/movie_videos.dart';
import '../../model/now_playing.dart';
import '../../model/popular.dart';
import '../../model/top_rated.dart';
import '../../model/upcoming.dart';

class TmdbRepository {
  final TmdbClient _client;

  const TmdbRepository(this._client);

  Future<NowPlaying> getNowPlaying({int page = 1}) async {
    final json = await _client.get(
      '/movie/now_playing',
      queryParameters: {'page': page},
    );
    return NowPlaying.fromJson(json);
  }

  Future<Popular> getPopular({int page = 1}) async {
    final json = await _client.get(
      '/movie/popular',
      queryParameters: {'page': page},
    );
    return Popular.fromJson(json);
  }

  Future<TopRated> getTopRated({int page = 1}) async {
    final json = await _client.get(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );
    return TopRated.fromJson(json);
  }

  Future<Upcoming> getUpcoming({int page = 1}) async {
    final json = await _client.get(
      '/movie/upcoming',
      queryParameters: {'page': page},
    );
    return Upcoming.fromJson(json);
  }

  Future<Movie> getTrendingMovies({
    String timeWindow = 'day',
    int page = 1,
  }) async {
    final json = await _client.get(
      '/trending/movie/$timeWindow',
      queryParameters: {'page': page},
    );
    return Movie.fromJson(json);
  }

  Future<MovieList> getGenres() async {
    final json = await _client.get('/genre/movie/list');
    return MovieList.fromJson(json);
  }

  Future<Movie> discoverMovies({
    int? genreId,
    int page = 1,
    String sortBy = 'popularity.desc',
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'sort_by': sortBy,
      'include_adult': false,
    };
    if (genreId != null) {
      params['with_genres'] = genreId;
    }
    final json = await _client.get('/discover/movie', queryParameters: params);
    return Movie.fromJson(json);
  }

  Future<Movie> searchMovies(String query, {int page = 1}) async {
    final json = await _client.get(
      '/search/movie',
      queryParameters: {
        'query': query,
        'page': page,
        'include_adult': false,
      },
    );
    return Movie.fromJson(json);
  }

  Future<MovieDetails> getMovieDetails(int movieId) async {
    final json = await _client.get('/movie/$movieId');
    return MovieDetails.fromJson(json);
  }

  Future<MovieImages> getMovieImages(int movieId) async {
    final json = await _client.get(
      '/movie/$movieId/images',
      queryParameters: {'include_image_language': 'en,null'},
    );
    return MovieImages.fromJson(json);
  }

  Future<MovieVideos> getMovieVideos(int movieId) async {
    final json = await _client.get('/movie/$movieId/videos');
    return MovieVideos.fromJson(json);
  }

  Future<MovieCredits> getMovieCredits(int movieId) async {
    final json = await _client.get('/movie/$movieId/credits');
    return MovieCredits.fromJson(json);
  }

  Future<Movie> getRecommendations(int movieId, {int page = 1}) async {
    final json = await _client.get(
      '/movie/$movieId/recommendations',
      queryParameters: {'page': page},
    );
    return Movie.fromJson(json);
  }

  Future<Movie> getSimilarMovies(int movieId, {int page = 1}) async {
    final json = await _client.get(
      '/movie/$movieId/similar',
      queryParameters: {'page': page},
    );
    return Movie.fromJson(json);
  }
}
