import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/cloudinary_url.dart';

/// Avatar rond : photo Cloudinary (ou initiale), anneau de progression
/// pendant l'envoi, et pastille « appareil photo ».
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.progress,
    this.onTap,
    this.radius = 56,
  });

  final String name;
  final String? photoUrl;
  final double? progress;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    // Taille réelle en pixels de l'écran (écrans haute densité).
    final pixels = (radius * 2 * MediaQuery.devicePixelRatioOf(context)).round();
    final url = photoUrl;

    return Semantics(
      button: onTap != null,
      label: 'Photo de profil',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: radius,
              backgroundColor: scheme.primaryContainer,
              foregroundImage: url == null
                  ? null
                  : CachedNetworkImageProvider(
                      cloudinaryTransform(url, size: pixels),
                    ),
              onForegroundImageError: url == null ? null : (_, _) {},
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: radius * 0.8,
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            if (progress != null)
              SizedBox.square(
                dimension: radius * 2 + 10,
                child: CircularProgressIndicator(
                  // À 100 % on enregistre encore dans Firebase : anneau indéterminé.
                  value: progress! < 1 ? progress : null,
                  strokeWidth: 4,
                ),
              ),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: scheme.primary,
                child: Icon(
                  Icons.photo_camera_rounded,
                  size: 18,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}