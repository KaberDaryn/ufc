import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/chat_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.eventSlug});

  final String? eventSlug;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();

  bool get _isEventChat => widget.eventSlug != null;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send(CloudAuthUser user) async {
    final chat = context.read<ChatController>();
    if (_isEventChat) {
      await chat.sendEventMessage(
        widget.eventSlug!,
        user,
        _messageController.text,
      );
    } else {
      await chat.sendGlobalMessage(user, _messageController.text);
    }
    if (chat.errorMessage == null) {
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final chat = context.watch<ChatController>();
    final user = auth.user;
    return Scaffold(
      appBar: UfcTopBar(
        title: _isEventChat ? 'Event Chat' : 'Fan Chat',
        showBack: true,
        backFallbackRoute: _isEventChat
            ? '/events/${widget.eventSlug}'
            : '/home',
      ),
      body: UfcPageContainer(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: Column(
          children: [
            if (!auth.isConfigured)
              const _ChatNotice(
                text:
                    'Firebase is not configured yet. Run flutterfire configure to enable real-time Firestore chat.',
              ),
            if (user == null)
              _ChatNotice(
                text: 'Sign in to send and read cloud chat.',
                actionLabel: 'Sign in',
                onAction: () => context.go('/auth'),
              )
            else
              Expanded(
                child: StreamBuilder<List<FanMessage>>(
                  stream: _isEventChat
                      ? chat.watchEventMessages(widget.eventSlug!)
                      : chat.watchGlobalMessages(),
                  builder: (context, snapshot) {
                    final messages = snapshot.data ?? const <FanMessage>[];
                    if (messages.isEmpty) {
                      return const UfcEmptyState(
                        title: 'No messages yet',
                        message:
                            'Messages will appear here in real time after Firebase is configured.',
                      );
                    }
                    return ListView.builder(
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return _MessageBubble(
                          message: message,
                          mine: message.uid == user.uid,
                        );
                      },
                    );
                  },
                ),
              ),
            if (user != null) ...[
              const SizedBox(height: UfcSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Write a fan message',
                        prefixIcon: Icon(Icons.message_outlined),
                      ),
                      onSubmitted: (_) => _send(user),
                    ),
                  ),
                  const SizedBox(width: UfcSpacing.sm),
                  FilledButton(
                    onPressed: chat.isSending ? null : () => _send(user),
                    child: const Text('SEND'),
                  ),
                ],
              ),
              if (chat.errorMessage != null) ...[
                const SizedBox(height: UfcSpacing.sm),
                Text(
                  chat.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatNotice extends StatelessWidget {
  const _ChatNotice({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: UfcSpacing.md),
      child: UfcEmptyState(
        title: 'Cloud chat unavailable',
        message: text,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.mine});

  final FanMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('HH:mm');
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: UfcSpacing.sm),
        padding: const EdgeInsets.all(UfcSpacing.md),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: mine
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${message.displayName} - ${formatter.format(message.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: UfcSpacing.xs),
            Text(message.text),
          ],
        ),
      ),
    );
  }
}
