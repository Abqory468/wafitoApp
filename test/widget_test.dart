import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wafitoapp/data/repositories/tmdb_repository.dart';
import 'package:wafitoapp/main.dart';
import 'package:wafitoapp/model/movie.dart' as movie_model;
import 'package:wafitoapp/model/movie_credits.dart';
import 'package:wafitoapp/model/movie_details.dart' as details_model;
import 'package:wafitoapp/model/movie_images.dart';
import 'package:wafitoapp/model/movie_list.dart' as list_model;
import 'package:wafitoapp/model/movie_videos.dart';
import 'package:wafitoapp/model/now_playing.dart' as now_playing_model;
import 'package:wafitoapp/model/popular.dart' as popular_model;
import 'package:wafitoapp/model/top_rated.dart' as top_rated_model;
import 'package:wafitoapp/model/upcoming.dart' as upcoming_model;

class MockTmdbRepository extends Mock implements TmdbRepository {}

void main() {
  late MockTmdbRepository mockRepo;

  setUp(() {
    mockRepo = MockTmdbRepository();

    when(() => mockRepo.getNowPlaying()).thenAnswer(
      (_) async => now_playing_model.NowPlaying(
        page: 1,
        totalPages: 1,
        totalResults: 1,
        results: [
          now_playing_model.Result(
            adult: false,
            backdropPath: null,
            genreIds: const [28],
            id: 1,
            title: 'Dune: Part Two',
            originalLanguage: 'en',
            originalTitle: 'Dune: Part Two',
            overview: 'Paul Atreides unites with the Fremen.',
            popularity: 200,
            posterPath: null,
            releaseDate: DateTime(2024, 3, 1),
            softcore: false,
            video: false,
            voteAverage: 8.3,
            voteCount: 5000,
          ),
        ],
      ),
    );

    when(() => mockRepo.getPopular()).thenAnswer(
      (_) async => popular_model.Popular(
        page: 1,
        totalPages: 1,
        totalResults: 1,
        results: [
          popular_model.Result(
            adult: false,
            backdropPath: null,
            genreIds: const [18],
            id: 2,
            title: 'Oppenheimer',
            originalLanguage: 'en',
            originalTitle: 'Oppenheimer',
            overview: 'The story of J. Robert Oppenheimer.',
            popularity: 180,
            posterPath: null,
            releaseDate: DateTime(2023, 7, 21),
            softcore: false,
            video: false,
            voteAverage: 8.1,
            voteCount: 8000,
          ),
        ],
      ),
    );

    when(() => mockRepo.getTopRated()).thenAnswer(
      (_) async => top_rated_model.TopRated(
        page: 1,
        totalPages: 1,
        totalResults: 0,
        results: const [],
      ),
    );

    when(() => mockRepo.getUpcoming()).thenAnswer(
      (_) async => upcoming_model.Upcoming(
        page: 1,
        totalPages: 1,
        totalResults: 0,
        results: const [],
      ),
    );

    when(() => mockRepo.getTrendingMovies()).thenAnswer(
      (_) async => movie_model.Movie(
        page: 1,
        totalPages: 1,
        totalResults: 0,
        results: const [],
      ),
    );

    when(() => mockRepo.getGenres()).thenAnswer(
      (_) async => list_model.MovieList(
        genres: [list_model.Genre(id: 28, name: 'Action')],
      ),
    );

    when(() => mockRepo.getMovieDetails(1)).thenAnswer(
      (_) async => details_model.MovieDetails(
        adult: false,
        backdropPath: null,
        belongsToCollection: null,
        budget: 190000000,
        genres: [details_model.Genre(id: 28, name: 'Action')],
        homepage: null,
        id: 1,
        imdbId: null,
        originCountry: const ['US'],
        originalLanguage: 'en',
        originalTitle: 'Dune: Part Two',
        overview: 'Paul Atreides unites with the Fremen.',
        popularity: 200,
        posterPath: null,
        productionCompanies: const [],
        productionCountries: const [],
        releaseDate: DateTime(2024, 3, 1),
        revenue: 700000000,
        runtime: 166,
        softcore: false,
        spokenLanguages: const [],
        status: 'Released',
        tagline: 'Long live the fighters.',
        title: 'Dune: Part Two',
        video: false,
        voteAverage: 8.3,
        voteCount: 5000,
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
  });

  testWidgets('Wafito renders Home, navigates to Detail, and adds to Watch Party',
      (WidgetTester tester) async {
    await tester.pumpWidget(WafitoApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('Wafito'), findsOneWidget);
    expect(find.text('Watch Film Together'), findsOneWidget);
    expect(find.text('Dune: Part Two'), findsOneWidget);
    expect(find.text('Popular Movies'), findsOneWidget);
    expect(find.text('Oppenheimer'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);

    // Tap on the featured movie to open MovieDetailPage
    await tester.tap(find.text('Dune: Part Two'));
    await tester.pumpAndSettle();

    expect(find.text('Synopsis'), findsOneWidget);
    expect(find.text('Add to Watch Party'), findsOneWidget);

    // Add to Watch Party
    await tester.tap(find.text('Add to Watch Party'));
    await tester.pumpAndSettle();
    expect(find.text('In Watch Party Queue'), findsOneWidget);

    // Navigate back and switch to Watch Party tab
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Movies queued to watch together'), findsOneWidget);
    expect(find.text('Dune: Part Two'), findsWidgets);
  });
}
