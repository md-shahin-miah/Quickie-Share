/// A failure the presentation layer can show in one sentence.
class Failure implements Exception {
  const Failure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Result of a use case: either a value or a [Failure].
sealed class Result<T> {
  const Result();

  R fold<R>(R Function(T value) ok, R Function(Failure failure) err) =>
      switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
