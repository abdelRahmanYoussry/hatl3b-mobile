import 'package:equatable/equatable.dart';

import '../../remote/failure.dart';

/// Ready-made request states. A feature state holds one field per request:
///
/// ```dart
/// class CategoriesState extends Equatable {
///   final GenericListState<CategoryModel> categories;
///   final GenericState select;
/// }
/// ```

/// A list (optionally paginated).
class GenericListState<T> extends Equatable {
  final List<T> data;
  final bool loading;
  final bool reloading;
  final bool loadingMore;
  final bool noMore;
  final int currentPage;
  final Failure? failure;

  const GenericListState({
    this.data = const [],
    this.loading = false,
    this.reloading = false,
    this.loadingMore = false,
    this.noMore = false,
    this.currentPage = 1,
    this.failure,
  });

  bool get isEmptyLoaded => !loading && failure == null && data.isEmpty;

  GenericListState<T> asLoading() => GenericListState<T>(loading: true);

  GenericListState<T> asReloading() =>
      GenericListState<T>(reloading: true, data: [...data], noMore: noMore, currentPage: currentPage);

  GenericListState<T> asLoadingMore() =>
      GenericListState<T>(loadingMore: true, data: [...data], noMore: noMore, currentPage: currentPage);

  GenericListState<T> asSuccess(List<T> data, {bool noMore = false}) =>
      GenericListState<T>(data: [...data], noMore: noMore);

  GenericListState<T> asSuccessMore(List<T> more) => GenericListState<T>(
        data: [...data, ...more],
        noMore: more.isEmpty,
        currentPage: currentPage + 1,
      );

  GenericListState<T> asFailed(Failure failure) =>
      GenericListState<T>(data: [...data], noMore: noMore, currentPage: currentPage, failure: failure);

  @override
  List<Object?> get props => [data, loading, reloading, loadingMore, noMore, currentPage, failure];
}

/// An action without returned data (submit, delete, join room...).
class GenericState extends Equatable {
  final bool success;
  final bool loading;
  final Failure? failure;

  const GenericState({this.success = false, this.loading = false, this.failure});

  GenericState asLoading() => const GenericState(loading: true);

  GenericState asSuccess() => const GenericState(success: true);

  GenericState asFailed(Failure failure) => GenericState(failure: failure);

  @override
  List<Object?> get props => [success, loading, failure];
}

/// A single object (details, profile...).
class GenericDataState<T> extends Equatable {
  final T? data;
  final bool loading;
  final Failure? failure;

  const GenericDataState({this.data, this.loading = false, this.failure});

  GenericDataState<T> asLoading() => GenericDataState<T>(loading: true, data: data);

  GenericDataState<T> asSuccess(T data) => GenericDataState<T>(data: data);

  GenericDataState<T> asFailed(Failure failure) => GenericDataState<T>(failure: failure, data: data);

  @override
  List<Object?> get props => [data, loading, failure];
}
