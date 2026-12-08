import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/movie_summary.dart';

class WatchlistCubit extends Cubit<List<MovieSummary>> {
  WatchlistCubit() : super(const []);

  bool isSaved(int movieId) => state.any((m) => m.id == movieId);

  void toggleMovie(MovieSummary movie) {
    if (isSaved(movie.id)) {
      emit(state.where((m) => m.id != movie.id).toList());
    } else {
      emit([movie, ...state]);
    }
  }

  void removeMovie(int movieId) {
    emit(state.where((m) => m.id != movieId).toList());
  }

  void clear() {
    emit(const []);
  }
}
