class FanMessage {
  const FanMessage({
    required this.id,
    required this.uid,
    required this.email,
    required this.displayName,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String email;
  final String displayName;
  final String text;
  final DateTime createdAt;
}

class CloudAuthUser {
  const CloudAuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  final String uid;
  final String email;
  final String displayName;
}

class CloudActionResult {
  const CloudActionResult._({this.message});

  const CloudActionResult.success() : this._();

  const CloudActionResult.failure(String message) : this._(message: message);

  final String? message;

  bool get isSuccess => message == null;
}
