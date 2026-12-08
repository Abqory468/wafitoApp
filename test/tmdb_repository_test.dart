import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wafitoapp/core/config/env_config.dart';
import 'package:wafitoapp/core/network/tmdb_client.dart';
import 'package:wafitoapp/data/repositories/tmdb_repository.dart';

class MockDio extends Mock implements Dio {}

class MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  group('TmdbClient', () {
    test('throws TmdbException when credentials are missing', () async {
      const emptyConfig = EnvConfig(readAccessToken: '', apiKey: '');
      final client = TmdbClient(envConfig: emptyConfig, dio: MockDio());

      expect(
        () => client.get('/movie/popular'),
        throwsA(isA<TmdbException>()),
      );
    });

    test('sends Bearer token in Authorization header when readAccessToken is set',
        () async {
      final mockDio = MockDio();
      const config = EnvConfig(readAccessToken: 'test_token', apiKey: 'test_key');
      final client = TmdbClient(envConfig: config, dio: mockDio);

      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/movie/popular',
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/movie/popular'),
          data: {'page': 1, 'results': [], 'total_pages': 1, 'total_results': 0},
          statusCode: 200,
        ),
      );

      final result = await client.get('/movie/popular');
      expect(result['page'], 1);

      final captured = verify(
        () => mockDio.get<Map<String, dynamic>>(
          '/movie/popular',
          queryParameters: any(named: 'queryParameters'),
          options: captureAny(named: 'options'),
        ),
      ).captured.single as Options;

      expect(captured.headers?['Authorization'], 'Bearer test_token');
    });
  });

  group('TmdbRepository', () {
    late MockTmdbClient mockClient;
    late TmdbRepository repository;

    setUp(() {
      mockClient = MockTmdbClient();
      repository = TmdbRepository(mockClient);
    });

    test('calls expected TMDB endpoints and parses responses', () async {
      final movieListPayload = {
        'page': 1,
        'results': [],
        'total_pages': 1,
        'total_results': 0,
      };

      when(() => mockClient.get(any(), queryParameters: any(named: 'queryParameters')))
          .thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        if (path == '/genre/movie/list') {
          return {'genres': [{'id': 28, 'name': 'Action'}]};
        }
        if (path == '/movie/10') {
          return {
            'id': 10,
            'title': 'Test Movie',
            'genres': [],
            'origin_country': [],
            'production_companies': [],
            'production_countries': [],
            'spoken_languages': [],
          };
        }
        if (path == '/movie/10/images') {
          return {'id': 10, 'backdrops': [], 'logos': [], 'posters': []};
        }
        if (path == '/movie/10/videos' || path == '/movie/10/credits') {
          return {'id': 10, 'results': [], 'cast': [], 'crew': []};
        }
        return movieListPayload;
      });

      final nowPlaying = await repository.getNowPlaying();
      final popular = await repository.getPopular();
      final topRated = await repository.getTopRated();
      final upcoming = await repository.getUpcoming();
      final trending = await repository.getTrendingMovies();
      final genres = await repository.getGenres();
      final discovered = await repository.discoverMovies(genreId: 28);
      final searched = await repository.searchMovies('Test');
      final details = await repository.getMovieDetails(10);
      final images = await repository.getMovieImages(10);
      final videos = await repository.getMovieVideos(10);
      final credits = await repository.getMovieCredits(10);
      final recs = await repository.getRecommendations(10);
      final similar = await repository.getSimilarMovies(10);

      expect(nowPlaying.page, 1);
      expect(popular.page, 1);
      expect(topRated.page, 1);
      expect(upcoming.page, 1);
      expect(trending.page, 1);
      expect(genres.genres.first.name, 'Action');
      expect(discovered.page, 1);
      expect(searched.page, 1);
      expect(details.title, 'Test Movie');
      expect(images.id, 10);
      expect(videos.id, 10);
      expect(credits.id, 10);
      expect(recs.page, 1);
      expect(similar.page, 1);
    });
  });
}
