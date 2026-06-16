import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController(text: 'UFC Fan');
  bool _registerMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final controller = context.read<AuthController>();
    if (_registerMode) {
      await controller.register(
        _emailController.text,
        _passwordController.text,
        _displayNameController.text,
      );
    } else {
      await controller.signIn(_emailController.text, _passwordController.text);
    }
    if (mounted && controller.isSignedIn) {
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'Cloud Auth',
        showBack: true,
        backFallbackRoute: '/home',
      ),
      body: UfcPageContainer(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(UfcSpacing.xl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _registerMode ? 'CREATE CLOUD ACCOUNT' : 'SIGN IN',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: UfcSpacing.sm),
                      Text(
                        'Firebase Auth is used for cloud chat and cloud favorites. If Firebase project files are missing, the app keeps local features available and disables cloud actions safely.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (!auth.isConfigured) ...[
                        const SizedBox(height: UfcSpacing.md),
                        const _AuthWarning(),
                      ],
                      const SizedBox(height: UfcSpacing.lg),
                      if (_registerMode) ...[
                        TextFormField(
                          controller: _displayNameController,
                          decoration: const InputDecoration(
                            labelText: 'Display name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                              value == null || value.trim().length < 2
                              ? 'Enter a display name.'
                              : null,
                        ),
                        const SizedBox(height: UfcSpacing.md),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (value) =>
                            value == null || !value.contains('@')
                            ? 'Enter a valid email.'
                            : null,
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (value) => value == null || value.length < 6
                            ? 'Use at least 6 characters.'
                            : null,
                      ),
                      if (auth.errorMessage != null) ...[
                        const SizedBox(height: UfcSpacing.md),
                        Text(
                          auth.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: UfcSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: auth.isLoading ? null : _submit,
                          child: Text(
                            auth.isLoading
                                ? 'PLEASE WAIT'
                                : _registerMode
                                ? 'REGISTER'
                                : 'SIGN IN',
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _registerMode = !_registerMode),
                        child: Text(
                          _registerMode
                              ? 'Already have an account? Sign in'
                              : 'Need an account? Register',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthWarning extends StatelessWidget {
  const _AuthWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UfcSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: const Text(
        'Firebase config is missing. Run flutterfire configure to enable real Firebase Auth and Firestore.',
      ),
    );
  }
}
