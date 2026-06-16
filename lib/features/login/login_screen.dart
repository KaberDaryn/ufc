import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/state/app_session_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.from});

  final String? from;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _division;
  String? _fighterSlug;
  bool _submitting = false;

  static const _divisionOptions = <String>[
    'Light Heavyweight',
    'Middleweight',
    'Heavyweight',
    'Featherweight',
    "Women's Flyweight",
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _division == null ||
        _fighterSlug == null) {
      return;
    }
    setState(() => _submitting = true);
    final session = context.read<AppSessionController>();
    await session.saveSetup(
      UserSetup(
        fanName: _nameController.text.trim(),
        favoriteDivision: _division!,
        favoriteFighterSlug: _fighterSlug!,
      ),
    );
    if (!mounted) {
      return;
    }
    final target = widget.from?.isNotEmpty == true ? widget.from! : '/home';
    context.go(target);
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: const UfcTopBar(title: 'Fan Setup'),
      body: FutureBuilder<List<Athlete>>(
        future: repository.loadAthletes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return UfcPageContainer(
              padding: const EdgeInsets.all(UfcSpacing.lg),
              child: UfcEmptyState(
                title: 'Setup unavailable',
                message: 'The onboarding roster could not be loaded.',
                actionLabel: 'Retry',
                onAction: () => setState(() {}),
              ),
            );
          }
          final athletes = snapshot.data ?? const <Athlete>[];
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: UfcPageContainer(
                    padding: const EdgeInsets.all(UfcSpacing.lg),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: UfcScaleIn(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutBack,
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
                                      'SET UP YOUR FAN PROFILE',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.displayMedium,
                                    ),
                                    const SizedBox(height: UfcSpacing.sm),
                                    Text(
                                      'Create a local fan profile to unlock saved items and keep your UFC preferences on this device.',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: UfcSpacing.lg),
                                    TextFormField(
                                      controller: _nameController,
                                      decoration: const InputDecoration(
                                        labelText: 'Fan name',
                                        prefixIcon: Icon(Icons.person_outline),
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().length < 2) {
                                          return 'Enter at least 2 characters.';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: UfcSpacing.md),
                                    DropdownButtonFormField<String>(
                                      initialValue: _division,
                                      decoration: const InputDecoration(
                                        labelText: 'Favorite division',
                                        prefixIcon: Icon(
                                          Icons.emoji_events_outlined,
                                        ),
                                      ),
                                      items: _divisionOptions
                                          .map(
                                            (division) => DropdownMenuItem(
                                              value: division,
                                              child: Text(division),
                                            ),
                                          )
                                          .toList(growable: false),
                                      onChanged: (value) => setState(() {
                                        _division = value;
                                      }),
                                      validator: (value) => value == null
                                          ? 'Choose a division.'
                                          : null,
                                    ),
                                    const SizedBox(height: UfcSpacing.md),
                                    DropdownButtonFormField<String>(
                                      initialValue: _fighterSlug,
                                      decoration: const InputDecoration(
                                        labelText: 'Favorite athlete',
                                        prefixIcon: Icon(
                                          Icons.sports_mma_outlined,
                                        ),
                                      ),
                                      items: athletes
                                          .map(
                                            (athlete) => DropdownMenuItem(
                                              value: athlete.slug,
                                              child: Text(athlete.name),
                                            ),
                                          )
                                          .toList(growable: false),
                                      onChanged: (value) => setState(() {
                                        _fighterSlug = value;
                                      }),
                                      validator: (value) => value == null
                                          ? 'Choose an athlete.'
                                          : null,
                                    ),
                                    const SizedBox(height: UfcSpacing.lg),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: _submitting ? null : _submit,
                                        icon: _submitting
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Icon(Icons.arrow_forward),
                                        label: Text(
                                          _submitting
                                              ? 'BUILDING PROFILE'
                                              : 'ENTER UFC APP',
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: UfcSpacing.md,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ), // UfcScaleIn
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
