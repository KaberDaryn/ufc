import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({
    super.key,
    this.title = 'Route not found',
    this.message =
        'The requested UFC page could not be resolved. Try heading back to the home feed.',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UfcTopBar(showBack: true),
      body: Center(
        child: UfcPageContainer(
          child: UfcEmptyState(
            title: title,
            message: message,
            actionLabel: 'Go Home',
            onAction: () => context.go('/home'),
          ),
        ),
      ),
    );
  }
}
