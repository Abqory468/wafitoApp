import 'package:equatable/equatable.dart';

import '../../model/movie.dart';
import '../../model/movie_credits.dart';
import '../../model/movie_details.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final MovieDetails? details;
  final MovieImages? images;
  final MovieVideos? videos;
  final MovieCredits? credits;
  final Movie? recommendations;
  final Movie? similar;
  final String? errorMessage;

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.details,
    this.images,
    this.videos,
    this.credits,
    this.recommendations,
    this.similar,
    this.errorMessage,
  });

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieDetails? details,
    MovieImages? images,
    MovieVideos? videos,
    MovieCredits? credits,
    Movie? recommendations,
    Movie? similar,
    String? errorMessage,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      details: details ?? this.details,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      credits: credits ?? this.credits,
      recommendations: recommendations ?? this.recommendations,
      similar: similar ?? this.similar,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        details,
        images,
        videos,
        credits,
        recommendations,
        similar,
        errorMessage,
      ];
}
