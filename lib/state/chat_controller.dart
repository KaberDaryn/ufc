import 'package:flutter/foundation.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firestore_chat_repository.dart';

class ChatController extends ChangeNotifier {
  ChatController(this._repository);

  final FirestoreChatRepository _repository;
  bool _isSending = false;
  String? _errorMessage;

  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  Stream<List<FanMessage>> watchGlobalMessages() {
    return _repository.watchGlobalMessages();
  }

  Stream<List<FanMessage>> watchEventMessages(String eventSlug) {
    return _repository.watchEventMessages(eventSlug);
  }

  Future<void> sendGlobalMessage(CloudAuthUser user, String text) {
    return _send(() => _repository.sendGlobalMessage(user: user, text: text));
  }

  Future<void> sendEventMessage(
    String eventSlug,
    CloudAuthUser user,
    String text,
  ) {
    return _send(
      () => _repository.sendEventMessage(
        eventSlug: eventSlug,
        user: user,
        text: text,
      ),
    );
  }

  Future<void> _send(Future<CloudActionResult> Function() action) async {
    _isSending = true;
    _errorMessage = null;
    notifyListeners();
    final result = await action();
    _isSending = false;
    _errorMessage = result.message;
    notifyListeners();
  }
}
