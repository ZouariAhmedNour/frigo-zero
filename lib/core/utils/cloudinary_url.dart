/// Ajoute une transformation Cloudinary à une URL d'image, pour obtenir
/// une miniature carrée de [size] pixels, centrée sur le visage, au format
/// et à la qualité optimaux pour l'appareil (WebP/AVIF…).
///
/// Les URL qui ne viennent pas de Cloudinary (ex. photo Google) sont
/// renvoyées telles quelles.
String cloudinaryTransform(String url, {required int size}) {
  const marker = '/image/upload/';
  final index = url.indexOf(marker);
  if (index == -1) return url;

  final insertAt = index + marker.length;
  final transformation = 'c_fill,g_face,w_$size,h_$size,q_auto,f_auto/';
  return url.substring(0, insertAt) + transformation + url.substring(insertAt);
}