import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../auth/data/firebase_auth_repository.dart';
import '../../food/data/firestore_food_repository.dart';
import '../domain/image_storage.dart';
import '../domain/profile_repository.dart';

/// Met à jour le profil dans Firebase Auth (affichage immédiat via
/// `userChanges()`) et dans Firestore (`users/{uid}`).
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository(this._auth, this._firestore, this._imageStorage);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ImageStorage _imageStorage;

  User get _user {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    return user;
  }

  DocumentReference<Map<String, dynamic>> _profileDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<Result<void>> updateDisplayName(String displayName) => Result.guard(
        () async {
          final user = _user;
          final name = displayName.trim();
          await user.updateDisplayName(name);
          await _profileDoc(user.uid).set(
            {'displayName': name, 'updatedAt': FieldValue.serverTimestamp()},
            SetOptions(merge: true),
          );
        },
        onError: _mapError,
      );

  @override
  Future<Result<void>> updatePhoto(
    String localFilePath, {
    void Function(double progress)? onProgress,
  }) async {
    final upload = await _imageStorage.uploadImage(
      localFilePath,
      onProgress: onProgress,
    );

    return upload.fold(
      ok: (url) => Result.guard(
        () async {
          final user = _user;
          await user.updatePhotoURL(url);
          await _profileDoc(user.uid).set(
            {'photoUrl': url, 'updatedAt': FieldValue.serverTimestamp()},
            SetOptions(merge: true),
          );
        },
        onError: _mapError,
      ),
      err: (failure) async => Result<void>.err(failure),
    );
  }

  static Failure _mapError(Object error) => error is FirebaseAuthException
      ? mapFirebaseAuthError(error)
      : mapFirestoreError(error);
}