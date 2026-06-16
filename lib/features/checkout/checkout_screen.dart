import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/features/not_found/not_found_screen.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, required this.eventSlug});

  final String eventSlug;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: UfcTopBar(
        title: 'Checkout',
        showBack: true,
        backFallbackRoute: '/events/$eventSlug',
      ),
      body: FutureBuilder<Event?>(
        future: repository.getEventBySlug(eventSlug),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: UfcLogoLoader());
          }
          final event = snapshot.data;
          if (event == null) {
            return const NotFoundScreen(
              title: 'Checkout unavailable',
              message: 'This event is not available for checkout.',
            );
          }
          return _CheckoutFlow(event: event);
        },
      ),
    );
  }
}

class _CheckoutFlow extends StatefulWidget {
  const _CheckoutFlow({required this.event});

  final Event event;

  @override
  State<_CheckoutFlow> createState() => _CheckoutFlowState();
}

class _CheckoutFlowState extends State<_CheckoutFlow> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'UFC Fan');
  final _emailController = TextEditingController(text: 'fan@example.com');
  final _cardController = TextEditingController(text: '4242 4242 4242 4242');
  final _expiryController = TextEditingController(text: '12/28');
  final _cvcController = TextEditingController(text: '123');

  int _step = 0;
  int _selectedPackage = 1;
  bool _isProcessing = false;
  String? _confirmationCode;

  static const _packages = [
    _TicketPackage(
      title: 'Early prelims',
      subtitle: 'Digital access',
      price: 49,
      perks: ['Live stream', 'Event reminder', 'Basic replay access'],
    ),
    _TicketPackage(
      title: 'Fight night pass',
      subtitle: 'Best for demo',
      price: 89,
      perks: ['Live stream', 'Main card', 'Prediction badge'],
    ),
    _TicketPackage(
      title: 'Octagon premium',
      subtitle: 'Full fan package',
      price: 149,
      perks: ['Main card', 'Premium replay', 'Digital poster'],
    ),
  ];

  _TicketPackage get _package => _packages[_selectedPackage];
  int get _serviceFee => max(6, (_package.price * 0.08).round());
  int get _total => _package.price + _serviceFee;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cardController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      setState(() => _step = 1);
      return;
    }
    setState(() {
      _isProcessing = true;
      _step = 2;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1450));
    if (!mounted) {
      return;
    }
    setState(() {
      _isProcessing = false;
      _confirmationCode = 'UFC-${widget.event.slug.hashCode.abs() % 9000 + 1000}';
      _step = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (_step + 1).clamp(1, 4) / 4;
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            _HeroHeader(event: widget.event),
            UfcPageContainer(
              padding: const EdgeInsets.all(UfcSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CheckoutProgress(progress: progress, step: _step),
                  const SizedBox(height: UfcSpacing.lg),
                  UfcAnimatedSwitcher(
                    child: switch (_step) {
                      0 => _PackageStep(
                          key: const ValueKey('packages'),
                          packages: _packages,
                          selectedIndex: _selectedPackage,
                          onSelected: (index) {
                            setState(() => _selectedPackage = index);
                          },
                        ),
                      1 => _PaymentStep(
                          key: const ValueKey('payment'),
                          formKey: _formKey,
                          nameController: _nameController,
                          emailController: _emailController,
                          cardController: _cardController,
                          expiryController: _expiryController,
                          cvcController: _cvcController,
                        ),
                      2 => _ReviewStep(
                          key: const ValueKey('review'),
                          event: widget.event,
                          package: _package,
                          serviceFee: _serviceFee,
                          total: _total,
                          isProcessing: _isProcessing,
                        ),
                      _ => _SuccessStep(
                          key: const ValueKey('success'),
                          event: widget.event,
                          package: _package,
                          total: _total,
                          confirmationCode: _confirmationCode ?? 'UFC-0000',
                        ),
                    },
                  ),
                  const SizedBox(height: UfcSpacing.lg),
                  if (_step < 3)
                    _BottomActions(
                      canGoBack: _step > 0 && !_isProcessing,
                      primaryLabel: _step == 0
                          ? 'CONTINUE'
                          : _step == 1
                          ? 'REVIEW PAYMENT'
                          : _isProcessing
                          ? 'PROCESSING'
                          : 'CONFIRM PAYMENT',
                      onBack: () => setState(() => _step -= 1),
                      onPrimary: _isProcessing
                          ? null
                          : () {
                              if (_step == 0) {
                                setState(() => _step = 1);
                              } else if (_step == 1) {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  setState(() => _step = 2);
                                }
                              } else {
                                _submitPayment();
                              }
                            },
                    ),
                  const SizedBox(height: UfcSpacing.md),
                  Text(
                    'Demo payment only. No card data is stored or sent to a payment provider.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.64,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_isProcessing)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.18),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(UfcSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const UfcLogoLoader(size: 72),
                        const SizedBox(height: UfcSpacing.md),
                        Text(
                          'PROCESSING PAYMENT',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          UfcImagePanel(
            subtitle: 'Secure checkout',
            imageUrl: event.imageUrl,
            title: event.title,
            height: 280,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.10),
                  Colors.black.withValues(alpha: 0.74),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(UfcSpacing.lg),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: UfcScaleIn(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DEMO CHECKOUT',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: UfcSpacing.xs),
                    Text(
                      event.headline.toUpperCase(),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  const _CheckoutProgress({required this.progress, required this.step});

  final double progress;
  final int step;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final labels = ['Package', 'Payment', 'Review', 'Done'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: primary,
                backgroundColor: primary.withValues(alpha: 0.16),
              ),
            );
          },
        ),
        const SizedBox(height: UfcSpacing.sm),
        Row(
          children: labels.asMap().entries.map((entry) {
            final isActive = entry.key <= step;
            return Expanded(
              child: Text(
                entry.value.toUpperCase(),
                textAlign: entry.key == 0
                    ? TextAlign.left
                    : entry.key == labels.length - 1
                    ? TextAlign.right
                    : TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isActive
                      ? primary
                      : Theme.of(context).colorScheme.onSurface.withValues(
                          alpha: 0.44,
                        ),
                  fontWeight: FontWeight.w800,
                ),
              ),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }
}

class _PackageStep extends StatelessWidget {
  const _PackageStep({
    super.key,
    required this.packages,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_TicketPackage> packages;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final children = packages.asMap().entries.map((entry) {
          return UfcStaggerItem(
            index: entry.key,
            child: _TicketPackageCard(
              package: entry.value,
              selected: entry.key == selectedIndex,
              onTap: () => onSelected(entry.key),
            ),
          );
        }).toList(growable: false);
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children
                .map(
                  (child) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: UfcSpacing.md),
                      child: child,
                    ),
                  ),
                )
                .toList(growable: false),
          );
        }
        return Column(
          children: children
              .map(
                (child) => Padding(
                  padding: const EdgeInsets.only(bottom: UfcSpacing.md),
                  child: child,
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _TicketPackageCard extends StatelessWidget {
  const _TicketPackageCard({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final _TicketPackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return UfcAnimatedButton(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(UfcSpacing.lg),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.10)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? primary : theme.dividerColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.confirmation_num : Icons.confirmation_num_outlined,
              color: primary,
            ),
            const SizedBox(height: UfcSpacing.md),
            Text(package.title.toUpperCase(), style: theme.textTheme.titleLarge),
            const SizedBox(height: UfcSpacing.xs),
            Text(package.subtitle),
            const SizedBox(height: UfcSpacing.md),
            Text('\$${package.price}', style: theme.textTheme.displayMedium),
            const SizedBox(height: UfcSpacing.md),
            ...package.perks.map(
              (perk) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.check, size: 16, color: primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(perk)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.cardController,
    required this.expiryController,
    required this.cvcController,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController cardController;
  final TextEditingController expiryController;
  final TextEditingController cvcController;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(UfcSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PAYMENT DETAILS', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: UfcSpacing.sm),
              const Text('Use demo card 4242 4242 4242 4242 for presentation.'),
              const SizedBox(height: UfcSpacing.lg),
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name on card',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    value == null || value.trim().length < 2 ? 'Enter a name' : null,
              ),
              const SizedBox(height: UfcSpacing.md),
              TextFormField(
                controller: emailController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email receipt',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  return text.contains('@') ? null : 'Enter a valid email';
                },
              ),
              const SizedBox(height: UfcSpacing.md),
              TextFormField(
                controller: cardController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                  LengthLimitingTextInputFormatter(19),
                ],
                decoration: const InputDecoration(
                  labelText: 'Card number',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (value) {
                  final digits = (value ?? '').replaceAll(' ', '');
                  return digits.length == 16 ? null : 'Enter 16 card digits';
                },
              ),
              const SizedBox(height: UfcSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: expiryController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Expiry',
                        hintText: 'MM/YY',
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        return RegExp(r'^\d{2}/\d{2}$').hasMatch(text)
                            ? null
                            : 'Use MM/YY';
                      },
                    ),
                  ),
                  const SizedBox(width: UfcSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: cvcController,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: const InputDecoration(labelText: 'CVC'),
                      validator: (value) {
                        final text = value ?? '';
                        return text.length >= 3 ? null : 'Enter CVC';
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    super.key,
    required this.event,
    required this.package,
    required this.serviceFee,
    required this.total,
    required this.isProcessing,
  });

  final Event event;
  final _TicketPackage package;
  final int serviceFee;
  final int total;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ORDER REVIEW', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: UfcSpacing.md),
            _ReceiptRow(label: 'Event', value: event.title),
            _ReceiptRow(label: 'Package', value: package.title),
            _ReceiptRow(label: 'Ticket', value: '\$${package.price}'),
            _ReceiptRow(label: 'Service fee', value: '\$$serviceFee'),
            const Divider(height: UfcSpacing.xl),
            _ReceiptRow(label: 'Total', value: '\$$total', emphasized: true),
            const SizedBox(height: UfcSpacing.md),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: isProcessing ? 1 : 0,
              child: const LinearProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({
    super.key,
    required this.event,
    required this.package,
    required this.total,
    required this.confirmationCode,
  });

  final Event event;
  final _TicketPackage package;
  final int total;
  final String confirmationCode;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return UfcScaleIn(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(UfcSpacing.xl),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: primary,
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: UfcSpacing.lg),
              Text(
                'PAYMENT CONFIRMED',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: UfcSpacing.sm),
              Text(
                'Demo receipt $confirmationCode for ${event.title}.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: UfcSpacing.lg),
              _ReceiptRow(label: 'Package', value: package.title),
              _ReceiptRow(label: 'Charged', value: '\$$total'),
              const SizedBox(height: UfcSpacing.lg),
              FilledButton.icon(
                onPressed: () => safeGoBack(
                  context,
                  fallbackRoute: '/events/${event.slug}',
                ),
                icon: const Icon(Icons.event_available),
                label: const Text('BACK TO EVENT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.headlineMedium
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.only(bottom: UfcSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label.toUpperCase())),
          const SizedBox(width: UfcSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.canGoBack,
    required this.primaryLabel,
    required this.onBack,
    required this.onPrimary,
  });

  final bool canGoBack;
  final String primaryLabel;
  final VoidCallback onBack;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (canGoBack)
          OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('BACK'),
          ),
        const Spacer(),
        FilledButton.icon(
          onPressed: onPrimary,
          icon: const Icon(Icons.lock_outline),
          label: Text(primaryLabel),
        ),
      ],
    );
  }
}

class _TicketPackage {
  const _TicketPackage({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.perks,
  });

  final String title;
  final String subtitle;
  final int price;
  final List<String> perks;
}
