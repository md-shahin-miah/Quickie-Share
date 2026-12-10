/// Base types for use cases. A use case does one thing and is the only way
/// the presentation layer reaches a repository.
abstract interface class UseCase<T, P> {
  Future<T> call(P params);
}

abstract interface class StreamUseCase<T, P> {
  Stream<T> call(P params);
}

class NoParams {
  const NoParams();
}
