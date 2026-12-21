import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/failure.dart';
import 'package:frigo_zero/core/error/result.dart';

void main() {
  test("guard renvoie Ok quand l'action réussit", () async {
    final result = await Result.guard(
      () async => 42,
      onError: (_) => const UnknownFailure(),
    );

    expect(result, isA<Ok<int>>());
    expect(result.fold(ok: (value) => value, err: (_) => -1), 42);
  });

  test('guard convertit une exception en Failure', () async {
    final result = await Result.guard<int>(
      () async => throw Exception('réseau coupé'),
      onError: (_) => const NetworkFailure(),
    );

    expect(result, isA<Err<int>>());
    expect(
      result.fold(ok: (_) => '', err: (failure) => failure.message),
      contains('connexion'),
    );
  });
}