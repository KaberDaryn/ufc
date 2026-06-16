# Assignment 8 Changelog

## Flutter Apprentice Chapters 20-21: Animations

Implemented and integrated:

- Page transitions: global fade + slide transitions in `lib/app/router/app_router.dart`.
- Button animation: `UfcAnimatedButton` press-scale effect on event cards and prediction buttons.
- Loading animation: `UfcLogoLoader` red circular loader and `UfcShimmer` loading skeletons.
- Real Lottie animation: `UfcLottieLoader` using `assets/lottie/ufc_octagon_loader.json`.
- Scale animation: `UfcScaleIn` with elastic entry behavior.
- Hero animation: `UfcHero` for athlete and news image transitions.
- Slide/stagger animation: `UfcStaggerItem` for lists, grids, and event-detail bouts.
- Animated switcher: fade + slide transitions for content state changes.
- Animated counters and progress bars in fight predictions.
- Pulse animation for live prediction indicators.
- Demo checkout/payment flow: package selection, form validation, animated review/progress, processing loader, and success confirmation at `/events/:eventSlug/checkout`.

## Fixes / polish

- Added missing `lib/data/models/content_models.g.dart` so JSON model factories compile.
- Reworked local saved-data layer to avoid dependency on a missing database generated file.
- Added `assets/lottie/` to `pubspec.yaml` assets.
- Updated app icons for Android, iOS, and Web from the supplied UFC logo.
- Added `assets/images/ufc_app_icon_source.png` as the icon source.
- Updated README and assignment notes for the new animation evidence.
- Added `BUY DEMO PASS` on event detail pages. This is a safe demo payment flow only; no real card data is stored or sent to a payment provider.

## Where to show the teacher

Open the app and go to:

1. Settings → Animation Showcase.
2. Athletes → open any athlete detail for Hero animation.
3. News → open any news detail for Hero + route transition.
4. Events → open event detail for staggered cards and fight prediction animations.
