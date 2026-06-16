import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/data/remote/firebase_bootstrap.dart';

class FirestoreFavoritesRepository {
  Future<bool> ensureConfigured() => FirebaseBootstrap.ensureConfigured();

  Stream<List<SavedItem>> watchFavorites(CloudAuthUser user) async* {
    if (!await ensureConfigured()) {
      yield const <SavedItem>[];
      return;
    }
    yield* _favoritesCollection(user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _mapFavorite(doc.id, doc.data()))
              .whereType<SavedItem>()
              .toList(growable: false),
        );
  }

  Future<CloudActionResult> saveFavorite({
    required CloudAuthUser user,
    required SavedItem item,
  }) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured. Cloud favorite sync skipped.',
      );
    }
    try {
      await _favoritesCollection(user.uid).doc(item.id).set({
        'itemType': item.itemType,
        'slug': item.slug,
        'title': item.title,
        'subtitle': item.subtitle,
        'imageUrl': item.imageUrl,
        'sourceUrl': item.sourceUrl,
        'createdAt': Timestamp.fromDate(item.createdAt),
        'syncedAt': FieldValue.serverTimestamp(),
      });
      return const CloudActionResult.success();
    } on Object catch (error) {
      return CloudActionResult.failure('$error');
    }
  }

  Future<CloudActionResult> deleteFavorite({
    required CloudAuthUser user,
    required String favoriteId,
  }) async {
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured. Cloud favorite sync skipped.',
      );
    }
    try {
      await _favoritesCollection(user.uid).doc(favoriteId).delete();
      return const CloudActionResult.success();
    } on Object catch (error) {
      return CloudActionResult.failure('$error');
    }
  }

  CollectionReference<Map<String, dynamic>> _favoritesCollection(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites');
  }

  SavedItem? _mapFavorite(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    final itemType = data['itemType'];
    final slug = data['slug'];
    final title = data['title'];
    final sourceUrl = data['sourceUrl'];
    if (itemType is! String ||
        slug is! String ||
        title is! String ||
        sourceUrl is! String) {
      return null;
    }
    return SavedItem(
      id: id,
      itemType: itemType,
      slug: slug,
      title: title,
      subtitle: data['subtitle'] as String?,
      imageUrl: data['imageUrl'] as String?,
      sourceUrl: sourceUrl,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }
}
