import 'failure.dart';

/// Résultat d'une opération qui peut échouer : soit [Ok] avec une valeur,
/// soit [Err] avec une [Failure]. Les repositories renvoient des `Result`
/// au lieu de lancer des exceptions.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  /// Traite les deux cas en une seule expression.
  R fold<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) =>
      switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };

  /// Exécute [action] et convertit toute exception en [Failure] via [onError].
  static Future<Result<R>> guard<R>(
    Future<R> Function() action, {
    required Failure Function(Object error) onError,
  }) async {
    try {
      return Result.ok(await action());
    } catch (error) {
      return Result.err(onError(error));
    }
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}