import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/tmdb_repository.dart';
import '../../model/movie.dart';
import '../../model/movie_credits.dart';
import '../../model/movie_details.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart';
import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  final TmdbRepository _repository;

  MovieDetailCubit(this._repository) : super(const MovieDetailState());

  Future<void> loadMovieDetail(int movieId) async {
    emit(state.copyWith(status: MovieDetailStatus.loading, errorMessage: null));
    try {
      final results = await Future.wait([
        _repository.getMovieDetails(movieId),
        _repository.getMovieImages(movieId),
        _repository.getMovieVideos(movieId),
        _repository.getMovieCredits(movieId),
        _repository.getRecommendations(movieId),
        _repository.getSimilarMovies(movieId),
      ]);

      emit(state.copyWith(
        status: MovieDetailStatus.loaded,
        details: results[0] as MovieDetails,
        images: results[1] as MovieImages,
        videos: results[2] as MovieVideos,
        credits: results[3] as MovieCredits,
        recommendations: results[4] as Movie,
        similar: results[5] as Movie,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MovieDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
