import 'package:equatable/equatable.dart';

import '../../model/movie.dart';

enum SearchStatus { initial, loading, loaded, empty, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<Result> results;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.results = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  bool get hasMore => currentPage < totalPages;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<Result>? results,
    int? currentPage,
    int? totalPages,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        results,
        currentPage,
        totalPages,
        isLoadingMore,
        errorMessage,
      ];
}
