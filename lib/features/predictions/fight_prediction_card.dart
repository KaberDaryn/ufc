// Widget: FightPredictionCard
// Embedded inside EventDetailScreen for each bout.
// Demonstrates: Chapter 19 Firebase Firestore feature +
//               Chapter 20-21 animations (scale, animated progress, pulse).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/fan_message.dart';
import 'package:ufc_app/data/remote/firestore_predictions_repository.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/predictions_controller.dart';

class FightPredictionCard extends StatelessWidget {
  const FightPredictionCard({
    super.key,
    required this.eventSlug,
    required this.boutIndex,
    required this.bout,
  });

  final String eventSlug;
  final int boutIndex;
  final FightBout bout;

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.watch<AuthController>();
    final predCtrl = context.watch<PredictionsController>();
    final user = authCtrl.user;

    return StreamBuilder<PredictionTally>(
      stream: predCtrl.watchTally(
        eventSlug: eventSlug,
        boutIndex: boutIndex,
        uid: user?.uid,
      ),
      initialData: const PredictionTally.empty(),
      builder: (context, snapshot) {
        final tally = snapshot.data ?? const PredictionTally.empty();
        return _PredictionCardBody(
          eventSlug: eventSlug,
          boutIndex: boutIndex,
          bout: bout,
          tally: tally,
          user: user,
          controller: predCtrl,
        );
      },
    );
  }
}

class _PredictionCardBody extends StatefulWidget {
  const _PredictionCardBody({
    required this.eventSlug,
    required this.boutIndex,
    required this.bout,
    required this.tally,
    required this.user,
    required this.controller,
  });

  final String eventSlug;
  final int boutIndex;
  final FightBout bout;
  final PredictionTally tally;
  final CloudAuthUser? user;
  final PredictionsController controller;

  @override
  State<_PredictionCardBody> createState() => _PredictionCardBodyState();
}

class _PredictionCardBodyState extends State<_PredictionCardBody>
    with SingleTickerProviderStateMixin {
  late AnimationController _barCtrl;
  late Animation<double> _redAnim;
  late Animation<double> _blueAnim;
  double _prevRed = 0.5;
  double _prevBlue = 0.5;

  @override
  void initState() {
    super.initState();
    _barCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _redAnim = Tween(begin: 0.5, end: widget.tally.redPercent).animate(
      CurvedAnimation(parent: _barCtrl, curve: Curves.easeOutCubic),
    );
    _blueAnim = Tween(begin: 0.5, end: widget.tally.bluePercent).animate(
      CurvedAnimation(parent: _barCtrl, curve: Curves.easeOutCubic),
    );
    _barCtrl.forward();
  }

  @override
  void didUpdateWidget(_PredictionCardBody old) {
    super.didUpdateWidget(old);
    if (old.tally.redPercent != widget.tally.redPercent) {
      _prevRed = old.tally.redPercent;
      _prevBlue = old.tally.bluePercent;
      _redAnim = Tween(begin: _prevRed, end: widget.tally.redPercent).animate(
        CurvedAnimation(parent: _barCtrl, curve: Curves.easeOutCubic),
      );
      _blueAnim =
          Tween(begin: _prevBlue, end: widget.tally.bluePercent).animate(
        CurvedAnimation(parent: _barCtrl, curve: Curves.easeOutCubic),
      );
      _barCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _barCtrl.dispose();
    super.dispose();
  }

  Future<void> _vote(String corner) async {
    if (widget.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to cast a prediction.')),
      );
      return;
    }
    final isSameVote = widget.tally.myVote == corner;
    if (isSameVote) {
      await widget.controller.retractVote(
        user: widget.user!,
        eventSlug: widget.eventSlug,
        boutIndex: widget.boutIndex,
      );
    } else {
      await widget.controller.castVote(
        user: widget.user!,
        eventSlug: widget.eventSlug,
        boutIndex: widget.boutIndex,
        corner: corner,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    const blue = Color(0xFF1A6FE0);

    final myVote = widget.tally.myVote;
    final total = widget.tally.total;

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: UfcSpacing.sm,
        horizontal: 0,
      ),
      child: Padding(
        padding: const EdgeInsets.all(UfcSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                UfcPulseRing(
                  color: primary,
                  size: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Fan Predictions',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const Spacer(),
                UfcAnimatedCounter(
                  count: total,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'votes',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
            const SizedBox(height: UfcSpacing.md),
            // Fighter names
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.bout.redCorner.toUpperCase(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: primary,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'VS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                    letterSpacing: 1,
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.bout.blueCorner.toUpperCase(),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: blue,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: UfcSpacing.sm),
            // Animated progress bar
            AnimatedBuilder(
              animation: _barCtrl,
              builder: (context, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: (_redAnim.value * 100).round(),
                        child: Container(height: 8, color: primary),
                      ),
                      Expanded(
                        flex: (_blueAnim.value * 100).round(),
                        child: Container(height: 8, color: blue),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            // Percentages
            AnimatedBuilder(
              animation: _barCtrl,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(_redAnim.value * 100).round()}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${(_blueAnim.value * 100).round()}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: UfcSpacing.md),
            // Vote buttons
            Row(
              children: [
                Expanded(
                  child: UfcAnimatedButton(
                    onTap: () => _vote('red'),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: myVote == 'red'
                            ? primary
                            : primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        myVote == 'red' ? '✓ PICKED' : 'PICK RED',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: myVote == 'red' ? Colors.white : primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: UfcSpacing.sm),
                Expanded(
                  child: UfcAnimatedButton(
                    onTap: () => _vote('blue'),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: myVote == 'blue'
                            ? blue
                            : blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: blue.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        myVote == 'blue' ? '✓ PICKED' : 'PICK BLUE',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: myVote == 'blue' ? Colors.white : blue,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
