import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/result.dart';
import 'package:frigo_zero/features/profile/data/cloudinary_image_storage.dart';

/// Faux serveur HTTP : renvoie la réponse donnée, sans réseau.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    await requestStream?.drain<void>();
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late File image;

  setUp(() async {
    image = File('${Directory.systemTemp.path}/frigo_zero_avatar_test.jpg');
    await image.writeAsBytes(List.filled(2048, 7));
  });

  tearDown(() async {
    if (await image.exists()) await image.delete();
  });

  CloudinaryImageStorage storageWith(_FakeAdapter adapter) =>
      CloudinaryImageStorage(
        Dio()..httpClientAdapter = adapter,
        cloudName: 'demo',
        uploadPreset: 'frigo_zero_avatars',
      );

  test("renvoie l'URL sécurisée envoyée par Cloudinary", () async {
    final adapter = _FakeAdapter(
      200,
      '{"secure_url": "https://res.cloudinary.com/demo/image/upload/v1/a.jpg"}',
    );

    final result = await storageWith(adapter).uploadImage(image.path);

    expect(
      result.fold(ok: (url) => url, err: (_) => ''),
      'https://res.cloudinary.com/demo/image/upload/v1/a.jpg',
    );
    expect(adapter.lastRequest?.path, contains('/v1_1/demo/image/upload'));
  });

  test('traduit un refus de Cloudinary en message lisible', () async {
    final adapter = _FakeAdapter(
      400,
      '{"error": {"message": "File size too large"}}',
    );

    final result = await storageWith(adapter).uploadImage(image.path);

    expect(result, isA<Err<String>>());
    expect(
      result.fold(ok: (_) => '', err: (failure) => failure.message),
      contains('File size too large'),
    );
  });
}