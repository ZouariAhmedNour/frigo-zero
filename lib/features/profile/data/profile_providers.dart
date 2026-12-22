import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../auth/data/auth_providers.dart';
import '../../food/data/food_providers.dart';
import '../domain/image_storage.dart';
import '../domain/profile_repository.dart';
import 'cloudinary_image_storage.dart';
import 'firebase_profile_repository.dart';

final dioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 30),
    ),
  ),
);

final imageStorageProvider = Provider<ImageStorage>(
  (ref) => CloudinaryImageStorage(
    ref.watch(dioProvider),
    cloudName: AppConfig.cloudinaryCloudName,
    uploadPreset: AppConfig.cloudinaryUploadPreset,
  ),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirebaseProfileRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
    ref.watch(imageStorageProvider),
  ),
);