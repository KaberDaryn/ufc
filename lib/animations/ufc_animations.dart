// UFC App – Animations Library
// Covers Chapter 19-21 animation concepts:
// hero, page-transition, slide, scale, fade, button ripple,
// staggered list, loading shimmer, lottie-style pulse

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

// ─────────────────────────────────────────────────────────
// 1. HERO ANIMATION WRAPPER
//    Wraps any child inside a Hero so it flies between routes.
// ─────────────────────────────────────────────────────────
class UfcHero extends StatelessWidget {
  const UfcHero({super.key, required this.tag, required this.child});

  final String tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: _flightShuttleBuilder,
      child: child,
    );
  }

  Widget _flightShuttleBuilder(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return direction == HeroFlightDirection.push
            ? toHeroContext.widget
            : fromHeroContext.widget;
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// 2. SLIDE TRANSITION PAGE (used in go_router pageBuilder)
// ─────────────────────────────────────────────────────────
class UfcSlideTransitionPage<T> extends Page<T> {
  const UfcSlideTransitionPage({
    required this.child,
    this.direction = AxisDirection.left,
    super.key,
  });

  final Widget child;
  final AxisDirection direction;

  @override
  Route<T> createRoute(BuildContext context) {
    return PageRouteBuilder<T>(
      settings: this,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        switch (direction) {
          case AxisDirection.left:
            begin = const Offset(1, 0);
          case AxisDirection.right:
            begin = const Offset(-1, 0);
          case AxisDirection.up:
            begin = const Offset(0, 1);
          case AxisDirection.down:
            begin = const Offset(0, -1);
        }
        final slide = Tween(begin: begin, end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        final fade = Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.5, curve: Curves.easeIn),
          ),
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// 3. SCALE ANIMATION – pops open from centre
// ─────────────────────────────────────────────────────────
class UfcScaleIn extends StatefulWidget {
  const UfcScaleIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.elasticOut,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final Alignment alignment;

  @override
  State<UfcScaleIn> createState() => _UfcScaleInState();
}

class _UfcScaleInState extends State<UfcScaleIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _scale = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: widget.curve));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      alignment: widget.alignment,
      child: widget.child,
    );
  }
}

// ─────────────────────────────────────────────────────────
// 4. STAGGERED SLIDE + FADE LIST ITEM
//    Wrap each list item; stagger via index * 60ms delay.
// ─────────────────────────────────────────────────────────
class UfcStaggerItem extends StatefulWidget {
  const UfcStaggerItem({
    super.key,
    required this.child,
    required this.index,
    this.baseDelay = const Duration(milliseconds: 60),
    this.duration = const Duration(milliseconds: 420),
  });

  final Widget child;
  final int index;
  final Duration baseDelay;
  final Duration duration;

  @override
  State<UfcStaggerItem> createState() => _UfcStaggerItemState();
}

class _UfcStaggerItemState extends State<UfcStaggerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    final delay = widget.baseDelay * widget.index;
    Future.delayed(delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 5. ANIMATED BUTTON – scales down on press, bounces back
// ─────────────────────────────────────────────────────────
class UfcAnimatedButton extends StatefulWidget {
  const UfcAnimatedButton({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleFactor = 0.93,
  });

  final Widget child;
  final VoidCallback onTap;
  final double scaleFactor;

  @override
  State<UfcAnimatedButton> createState() => _UfcAnimatedButtonState();
}

class _UfcAnimatedButtonState extends State<UfcAnimatedButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween(
      begin: 1.0,
      end: widget.scaleFactor,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 6. SHIMMER LOADING PLACEHOLDER
//    Mimics a Lottie loading skeleton with gradient sweep.
// ─────────────────────────────────────────────────────────
class UfcShimmer extends StatefulWidget {
  const UfcShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<UfcShimmer> createState() => _UfcShimmerState();
}

class _UfcShimmerState extends State<UfcShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _shimmer = Tween(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE0E0E0);
    final highlight = isDark
        ? const Color(0xFF2E2E2E)
        : const Color(0xFFF5F5F5);

    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [base, highlight, base],
                stops: [
                  (_shimmer.value).clamp(0.0, 1.0),
                  ((_shimmer.value + 1) / 2).clamp(0.0, 1.0),
                  ((_shimmer.value + 2) / 2).clamp(0.0, 1.0),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// 7. PULSE RING – Lottie-style attention animation
//    A pulsing ring useful on live/upcoming event badges.
// ─────────────────────────────────────────────────────────
class UfcPulseRing extends StatefulWidget {
  const UfcPulseRing({
    super.key,
    required this.child,
    this.color,
    this.size = 12.0,
  });

  final Widget child;
  final Color? color;
  final double size;

  @override
  State<UfcPulseRing> createState() => _UfcPulseRingState();
}

class _UfcPulseRingState extends State<UfcPulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _scale = Tween(
      begin: 0.8,
      end: 2.2,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = Tween(
      begin: 0.7,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size * 2.5,
      height: widget.size * 2.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) => Transform.scale(
              scale: _scale.value,
              child: Opacity(
                opacity: _opacity.value,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 8. RED CIRCLE LOADER
//    App-wide loading indicator with UFC red styling.
// ─────────────────────────────────────────────────────────
class UfcLogoLoader extends StatelessWidget {
  const UfcLogoLoader({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SizedBox.square(
          dimension: size * 0.72,
          child: CircularProgressIndicator(
            color: color,
            strokeWidth: (size * 0.08).clamp(3.0, 6.0),
            strokeCap: StrokeCap.round,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 9. REAL LOTTIE LOADER
//    Uses an included JSON vector animation asset.
// ─────────────────────────────────────────────────────────
class UfcLottieLoader extends StatelessWidget {
  const UfcLottieLoader({super.key, this.size = 96, this.repeat = true});

  final double size;
  final bool repeat;

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/lottie/ufc_octagon_loader.json',
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: repeat,
      errorBuilder: (context, error, stackTrace) => UfcLogoLoader(size: size),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 10. CROSS-FADE ANIMATED SWITCHER
//    Drop-in replacement for switching content states.
// ─────────────────────────────────────────────────────────
class UfcAnimatedSwitcher extends StatelessWidget {
  const UfcAnimatedSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────
// 11. FAVOURITE HEART BURST – scale + color tween on save
// ─────────────────────────────────────────────────────────
class UfcFavBurst extends StatefulWidget {
  const UfcFavBurst({
    super.key,
    required this.isFav,
    required this.onToggle,
    this.size = 28.0,
  });

  final bool isFav;
  final VoidCallback onToggle;
  final double size;

  @override
  State<UfcFavBurst> createState() => _UfcFavBurstState();
}

class _UfcFavBurstState extends State<UfcFavBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(UfcFavBurst old) {
    super.didUpdateWidget(old);
    if (widget.isFav != old.isFav && widget.isFav) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: widget.onToggle,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value,
          child: Icon(
            widget.isFav ? Icons.favorite : Icons.favorite_border,
            color: widget.isFav ? primary : null,
            size: widget.size,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 12. SHARED-AXIS PAGE TRANSITION (from 'animations' pkg pattern)
//     Implemented natively here so no extra package needed
//     while still demonstrating shared-axis concept.
// ─────────────────────────────────────────────────────────
class UfcSharedAxisTransition extends StatelessWidget {
  const UfcSharedAxisTransition({
    super.key,
    required this.animation,
    required this.child,
    this.isEntering = true,
  });

  final Animation<double> animation;
  final Widget child;
  final bool isEntering;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: Tween(begin: 0.0, end: 1.0).animate(curved),
      child: SlideTransition(
        position: Tween(
          begin: isEntering ? const Offset(0.06, 0) : const Offset(-0.06, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 13. ANIMATED COUNTER – number rolls up like a slot machine
// ─────────────────────────────────────────────────────────
class UfcAnimatedCounter extends StatefulWidget {
  const UfcAnimatedCounter({super.key, required this.count, this.style});

  final int count;
  final TextStyle? style;

  @override
  State<UfcAnimatedCounter> createState() => _UfcAnimatedCounterState();
}

class _UfcAnimatedCounterState extends State<UfcAnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  int _prev = 0;

  @override
  void initState() {
    super.initState();
    _prev = widget.count;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _anim = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(UfcAnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) {
      _prev = old.count;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final value = (_prev + (_anim.value * (widget.count - _prev))).round();
        return Text('$value', style: widget.style);
      },
    );
  }
}
