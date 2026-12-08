import 'package:flutter_test/flutter_test.dart';
import 'package:wafitoapp/model/movie.dart';
import 'package:wafitoapp/model/movie_credits.dart';
import 'package:wafitoapp/model/movie_details.dart';
import 'package:wafitoapp/model/movie_images.dart';
import 'package:wafitoapp/model/movie_list.dart';
import 'package:wafitoapp/model/movie_videos.dart';
import 'package:wafitoapp/model/now_playing.dart';
import 'package:wafitoapp/model/popular.dart';
import 'package:wafitoapp/model/top_rated.dart';
import 'package:wafitoapp/model/upcoming.dart';

void main() {
  group('TMDB Models Null-Safe Parsing', () {
    test('Movie.fromJson handles missing optional fields and empty releaseDate', () {
      final json = {
        'page': 1,
        'total_pages': 1,
        'total_results': 1,
        'results': [
          {
            'id': 101,
            'title': 'Wafito Night',
            'original_language': 'ja',
            'original_title': 'Wafito Night',
            'overview': 'A great movie.',
            'popularity': 120.5,
            'poster_path': null,
            'backdrop_path': null,
            'release_date': '',
            'vote_average': 8,
            'vote_count': 42,
            'genre_ids': [28, 12],
          }
        ],
      };

      final movie = Movie.fromJson(json);
      expect(movie.results.length, 1);
      expect(movie.results.first.title, 'Wafito Night');
      expect(movie.results.first.posterPath, isNull);
      expect(movie.results.first.releaseDate, isNull);
      expect(movie.results.first.softcore, isFalse);
      expect(movie.results.first.voteAverage, 8.0);
    });

    test('NowPlaying, Popular, TopRated, Upcoming parse safely', () {
      final baseListJson = {
        'dates': {'maximum': '2026-12-01', 'minimum': '2026-11-01'},
        'page': 1,
        'total_pages': 2,
        'total_results': 10,
        'results': [
          {
            'id': 1,
            'title': 'Sample',
            'original_language': 'ko',
            'original_title': 'Sample',
            'overview': 'Overview',
            'popularity': 99.1,
            'poster_path': '/poster.jpg',
            'backdrop_path': '/backdrop.jpg',
            'release_date': '2026-11-20',
            'vote_average': 7.5,
            'vote_count': 100,
            'genre_ids': [18],
          }
        ],
      };

      expect(NowPlaying.fromJson(baseListJson).results.first.title, 'Sample');
      expect(Popular.fromJson(baseListJson).results.first.title, 'Sample');
      expect(TopRated.fromJson(baseListJson).results.first.title, 'Sample');
      expect(
        Upcoming.fromJson(baseListJson).results.first.originalLanguage,
        'ko',
      );
    });

    test('MovieDetails handles null belongs_to_collection and nullable strings', () {
      final json = {
        'id': 550,
        'title': 'Fight Club',
        'original_title': 'Fight Club',
        'original_language': 'en',
        'overview': 'An insomniac office worker...',
        'popularity': 65.4,
        'poster_path': '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
        'backdrop_path': null,
        'belongs_to_collection': null,
        'budget': 63000000,
        'revenue': 100853753,
        'runtime': 139,
        'status': 'Released',
        'tagline': null,
        'homepage': null,
        'imdb_id': null,
        'release_date': '1999-10-15',
        'vote_average': 8.4,
        'vote_count': 28000,
        'genres': [
          {'id': 18, 'name': 'Drama'}
        ],
        'origin_country': ['US'],
        'production_companies': [
          {'id': 508, 'logo_path': null, 'name': 'Regency', 'origin_country': 'US'}
        ],
        'production_countries': [
          {'iso_3166_1': 'US', 'name': 'United States of America'}
        ],
        'spoken_languages': [
          {'english_name': 'English', 'iso_639_1': 'en', 'name': 'English'}
        ],
      };

      final details = MovieDetails.fromJson(json);
      expect(details.id, 550);
      expect(details.belongsToCollection, isNull);
      expect(details.genres.first.name, 'Drama');
      expect(details.productionCompanies.first.logoPath, isNull);
    });

    test('MovieImages, MovieVideos, MovieList, MovieCredits parse safely', () {
      final images = MovieImages.fromJson({
        'id': 550,
        'backdrops': [
          {
            'aspect_ratio': 1.778,
            'height': 1080,
            'file_path': '/bg.jpg',
            'vote_average': 5.3,
            'vote_count': 10,
            'width': 1920,
          }
        ],
        'logos': [],
        'posters': [],
      });
      expect(images.backdrops.first.filePath, '/bg.jpg');

      final videos = MovieVideos.fromJson({
        'id': 550,
        'results': [
          {
            'id': 'v1',
            'key': 'qtRKdVHc-cE',
            'name': 'Official Trailer',
            'site': 'YouTube',
            'type': 'Trailer',
            'official': true,
            'size': 1080,
          }
        ],
      });
      expect(videos.results.first.key, 'qtRKdVHc-cE');

      final genres = MovieList.fromJson({
        'genres': [
          {'id': 28, 'name': 'Action'}
        ]
      });
      expect(genres.genres.first.name, 'Action');

      final credits = MovieCredits.fromJson({
        'id': 550,
        'cast': [
          {
            'id': 819,
            'name': 'Edward Norton',
            'character': 'The Narrator',
            'profile_path': '/5XBzD5WuTyVQZeS4VI25z2moMeY.jpg',
            'order': 0,
          }
        ],
        'crew': [],
      });
      expect(credits.cast.first.name, 'Edward Norton');
    });
  });
}
