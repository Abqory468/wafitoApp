import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/tmdb_repository.dart';
import '../../model/movie.dart';
import '../../model/movie_list.dart';
import '../../model/now_playing.dart';
import '../../model/popular.dart';
import '../../model/top_rated.dart';
import '../../model/upcoming.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final TmdbRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> loadHome() async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));
    try {
      final results = await Future.wait([
        _repository.getNowPlaying(),
        _repository.getPopular(),
        _repository.getTopRated(),
        _repository.getUpcoming(),
        _repository.getTrendingMovies(),
        _repository.getGenres(),
      ]);

      emit(state.copyWith(
        status: HomeStatus.loaded,
        nowPlaying: results[0] as NowPlaying,
        popular: results[1] as Popular,
        topRated: results[2] as TopRated,
        upcoming: results[3] as Upcoming,
        trending: results[4] as Movie,
        genres: (results[5] as MovieList).genres,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> selectGenre(int? genreId) async {
    if (genreId == null || genreId == state.selectedGenreId) {
      emit(state.copyWith(
        clearSelectedGenre: true,
        clearDiscovered: true,
        isDiscoverLoading: false,
      ));
      return;
    }

    emit(state.copyWith(
      selectedGenreId: genreId,
      isDiscoverLoading: true,
    ));

    try {
      final discovered = await _repository.discoverMovies(genreId: genreId);
      emit(state.copyWith(
        discoveredByGenre: discovered,
        isDiscoverLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isDiscoverLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }
}
