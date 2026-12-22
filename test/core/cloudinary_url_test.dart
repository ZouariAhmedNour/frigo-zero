import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/utils/cloudinary_url.dart';

void main() {
  test('insère la transformation après /image/upload/', () {
    const url =
        'https://res.cloudinary.com/demo/image/upload/v17/frigo_zero/avatars/abc.jpg';

    expect(
      cloudinaryTransform(url, size: 300),
      'https://res.cloudinary.com/demo/image/upload/'
      'c_fill,g_face,w_300,h_300,q_auto,f_auto/v17/frigo_zero/avatars/abc.jpg',
    );
  });

  test('laisse intacte une URL qui ne vient pas de Cloudinary', () {
    const google = 'https://lh3.googleusercontent.com/a/photo.jpg';

    expect(cloudinaryTransform(google, size: 300), google);
  });
}