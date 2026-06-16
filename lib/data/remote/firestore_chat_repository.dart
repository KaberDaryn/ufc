import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firebase_bootstrap.dart';

class FirestoreChatRepository {
  Future<bool> ensureConfigured() => FirebaseBootstrap.ensureConfigured();

  Stream<List<FanMessage>> watchGlobalMessages() async* {
    if (!await ensureConfigured()) {
      yield const <FanMessage>[];
      return;
    }
    yield* _messagesQuery(
      FirebaseFirestore.instance.collection('fan_messages'),
    );
  }

  Stream<List<FanMessage>> watchEventMessages(String eventSlug) async* {
    if (!await ensureConfigured()) {
      yield const <FanMessage>[];
      return;
    }
    yield* _messagesQuery(
      FirebaseFirestore.instance
          .collection('event_threads')
          .doc(eventSlug)
          .collection('messages'),
    );
  }

  Future<CloudActionResult> sendGlobalMessage({
    required CloudAuthUser user,
    required String text,
  }) {
    return _sendMessage(
      collection: FirebaseFirestore.instance.collection('fan_messages'),
      user: user,
      text: text,
    );
  }

  Future<CloudActionResult> sendEventMessage({
    required String eventSlug,
    required CloudAuthUser user,
    required String text,
  }) {
    return _sendMessage(
      collection: FirebaseFirestore.instance
          .collection('event_threads')
          .doc(eventSlug)
          .collection('messages'),
      user: user,
      text: text,
    );
  }

  Stream<List<FanMessage>> _messagesQuery(CollectionReference collection) {
    return collection
        .orderBy('createdAt', descending: false)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _mapMessage(doc.id, doc.data()))
              .whereType<FanMessage>()
              .toList(growable: false),
        );
  }

  Future<CloudActionResult> _sendMessage({
    required CollectionReference collection,
    required CloudAuthUser user,
    required String text,
  }) async {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      return const CloudActionResult.failure('Message cannot be empty.');
    }
    if (!await ensureConfigured()) {
      return const CloudActionResult.failure(
        'Firebase is not configured. Run flutterfire configure first.',
      );
    }
    try {
      await collection.add({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'text': normalized,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const CloudActionResult.success();
    } on Object catch (error) {
      return CloudActionResult.failure('$error');
    }
  }

  FanMessage? _mapMessage(String id, Object? rawData) {
    if (rawData is! Map<String, Object?>) {
      return null;
    }
    final timestamp = rawData['createdAt'];
    return FanMessage(
      id: id,
      uid: rawData['uid'] as String? ?? '',
      email: rawData['email'] as String? ?? '',
      displayName: rawData['displayName'] as String? ?? 'UFC fan',
      text: rawData['text'] as String? ?? '',
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }
}
