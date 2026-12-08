import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wafitoapp/data/repositories/tmdb_repository.dart';
import 'package:wafitoapp/logic/home/home_cubit.dart';
import 'package:wafitoapp/logic/home/home_state.dart';
import 'package:wafitoapp/logic/movie_detail/movie_detail_cubit.dart';
import 'package:wafitoapp/logic/movie_detail/movie_detail_state.dart';
import 'package:wafitoapp/logic/search/search_bloc.dart';
import 'package:wafitoapp/logic/search/search_event.dart';
import 'package:wafitoapp/logic/search/search_state.dart';
import 'package:wafitoapp/logic/watchlist/watchlist_cubit.dart';
import 'package:wafitoapp/model/movie.dart' as movie_model;
import 'package:wafitoapp/model/movie_credits.dart';
import 'package:wafitoapp/model/movie_details.dart' as details_model;
import 'package:wafitoapp/model/movie_images.dart';
import 'package:wafitoapp/model/movie_list.dart' as list_model;
import 'package:wafitoapp/model/movie_summary.dart';
import 'package:wafitoapp/model/movie_videos.dart';
import 'package:wafitoapp/model/now_playing.dart';
import 'package:wafitoapp/model/popular.dart';
import 'package:wafitoapp/model/top_rated.dart';
import 'package:wafitoapp/model/upcoming.dart';

class MockTmdbRepository extends Mock implements TmdbRepository {}

void main() {
  late MockTmdbRepository mockRepo;

  final sampleMovieResult = movie_model.Result(
    adult: false,
    backdropPath: '/bg.jpg',
    genreIds: const [28],
    id: 1,
    title: 'Inception',
    originalLanguage: 'en',
    originalTitle: 'Inception',
    overview: 'Dream within a dream.',
    popularity: 100,
    posterPath: '/poster.jpg',
    releaseDate: DateTime(2010, 7, 16),
    softcore: false,
    video: false,
    voteAverage: 8.8,
    voteCount: 35000,
  );

  setUp(() {
    mockRepo = MockTmdbRepository();
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'emits [loading, loaded] when loadHome succeeds',
      build: () {
        when(() => mockRepo.getNowPlaying()).thenAnswer(
          (_) async => NowPlaying(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => mockRepo.getPopular()).thenAnswer(
          (_) async => Popular(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => mockRepo.getTopRated()).thenAnswer(
          (_) async => TopRated(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => mockRepo.getUpcoming()).thenAnswer(
          (_) async => Upcoming(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => mockRepo.getTrendingMovies()).thenAnswer(
          (_) async => movie_model.Movie(
            page: 1,
            results: [sampleMovieResult],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => mockRepo.getGenres()).thenAnswer(
          (_) async => list_model.MovieList(
            genres: [list_model.Genre(id: 28, name: 'Action')],
          ),
        );
        return HomeCubit(mockRepo);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.loaded)
            .having((s) => s.genres.length, 'genres.length', 1)
            .having((s) => s.trending?.results.first.title, 'trending', 'Inception'),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits [loading, error] when loadHome fails',
      build: () {
        when(() => mockRepo.getNowPlaying()).thenThrow(Exception('API down'));
        return HomeCubit(mockRepo);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.error),
      ],
    );
  });

  group('SearchBloc', () {
    blocTest<SearchBloc, SearchState>(
      'emits [loading, loaded] and supports SearchLoadMore',
      build: () {
        when(() => mockRepo.searchMovies('Inception', page: 1)).thenAnswer(
          (_) async => movie_model.Movie(
            page: 1,
            results: [sampleMovieResult],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        when(() => mockRepo.searchMovies('Inception', page: 2)).thenAnswer(
          (_) async => movie_model.Movie(
            page: 2,
            results: [sampleMovieResult],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        return SearchBloc(mockRepo);
      },
      act: (bloc) async {
        bloc.add(const SearchQueryChanged('Inception'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const SearchLoadMore());
      },
      expect: () => [
        const SearchState(status: SearchStatus.loading, query: 'Inception'),
        SearchState(
          status: SearchStatus.loaded,
          query: 'Inception',
          results: [sampleMovieResult],
          currentPage: 1,
          totalPages: 2,
        ),
        SearchState(
          status: SearchStatus.loaded,
          query: 'Inception',
          results: [sampleMovieResult],
          currentPage: 1,
          totalPages: 2,
          isLoadingMore: true,
        ),
        SearchState(
          status: SearchStatus.loaded,
          query: 'Inception',
          results: [sampleMovieResult, sampleMovieResult],
          currentPage: 2,
          totalPages: 2,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits [loading, empty] when no results found',
      build: () {
        when(() => mockRepo.searchMovies('zzzz', page: 1)).thenAnswer(
          (_) async => movie_model.Movie(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        return SearchBloc(mockRepo);
      },
      act: (bloc) => bloc.add(const SearchQueryChanged('zzzz')),
      expect: () => [
        const SearchState(status: SearchStatus.loading, query: 'zzzz'),
        const SearchState(
          status: SearchStatus.empty,
          query: 'zzzz',
          results: [],
          currentPage: 1,
          totalPages: 1,
        ),
      ],
    );
  });

  group('MovieDetailCubit', () {
    blocTest<MovieDetailCubit, MovieDetailState>(
      'emits [loading, loaded] when detail endpoints succeed',
      build: () {
        when(() => mockRepo.getMovieDetails(1)).thenAnswer(
          (_) async => details_model.MovieDetails(
            adult: false,
            backdropPath: '/bg.jpg',
            belongsToCollection: null,
            budget: 0,
            genres: [details_model.Genre(id: 28, name: 'Action')],
            homepage: null,
            id: 1,
            imdbId: null,
            originCountry: const ['US'],
            originalLanguage: 'en',
            originalTitle: 'Inception',
            overview: 'Dream within a dream.',
            popularity: 100,
            posterPath: '/poster.jpg',
            productionCompanies: const [],
            productionCountries: const [],
            releaseDate: DateTime(2010, 7, 16),
            revenue: 0,
            runtime: 148,
            softcore: false,
            spokenLanguages: const [],
            status: 'Released',
            tagline: 'Your mind is the scene of the crime.',
            title: 'Inception',
            video: false,
            voteAverage: 8.8,
            voteCount: 35000,
          ),
        );
        when(() => mockRepo.getMovieImages(1)).thenAnswer(
          (_) async => MovieImages(
            id: 1,
            backdrops: const [],
            logos: const [],
            posters: const [],
          ),
        );
        when(() => mockRepo.getMovieVideos(1)).thenAnswer(
          (_) async => MovieVideos(id: 1, results: const []),
        );
        when(() => mockRepo.getMovieCredits(1)).thenAnswer(
          (_) async => MovieCredits(id: 1, cast: const [], crew: const []),
        );
        when(() => mockRepo.getRecommendations(1)).thenAnswer(
          (_) async => movie_model.Movie(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => mockRepo.getSimilarMovies(1)).thenAnswer(
          (_) async => movie_model.Movie(
            page: 1,
            results: const [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        return MovieDetailCubit(mockRepo);
      },
      act: (cubit) => cubit.loadMovieDetail(1),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        isA<MovieDetailState>()
            .having((s) => s.status, 'status', MovieDetailStatus.loaded)
            .having((s) => s.details?.title, 'details.title', 'Inception'),
      ],
    );
  });

  group('WatchlistCubit', () {
    const movie = MovieSummary(
      id: 99,
      title: 'Interstellar',
      overview: 'Space',
      voteAverage: 8.7,
      voteCount: 30000,
    );

    blocTest<WatchlistCubit, List<MovieSummary>>(
      'toggles movie in and out of watchlist',
      build: () => WatchlistCubit(),
      act: (cubit) {
        cubit.toggleMovie(movie);
        cubit.toggleMovie(movie);
      },
      expect: () => [
        [movie],
        <MovieSummary>[],
      ],
    );
  });
}
