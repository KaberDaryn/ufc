# UFC App – Assignment 8 (Endterm + Final)

## Overview
This submission covers **two assignments**:

| Assignment | Chapter | Requirement |
|---|---|---|
| Endterm | Ch. 19 | New Firebase feature |
| Final | Ch. 20-21 | Multiple animation types |

---

## Endterm – Chapter 19: Fight Predictions (Firebase Feature)

### What was added
A **fan voting / fight predictions** system where users can pick who they think will win each bout on an upcoming event card. Votes are stored live in **Firebase Firestore** and update in real time across all users.

### Firestore structure
```
fight_predictions/
  {eventSlug}_bout{N}/
    votes/
      {uid}:  { corner: 'red'|'blue', displayName, createdAt }
```

### New files
| File | Purpose |
|---|---|
| `lib/data/remote/firestore_predictions_repository.dart` | Firestore CRUD + stream |
| `lib/state/predictions_controller.dart` | ChangeNotifier controller |
| `lib/features/predictions/fight_prediction_card.dart` | UI widget embedded in event detail |

### How it works
1. Open **Events → Any event → scroll to a bout**
2. A `FightPredictionCard` appears under each fight listing
3. Tap **PICK RED** or **PICK BLUE** to vote (requires sign-in)
4. The animated progress bar updates live as votes come in
5. Tap your own corner again to **retract** your vote

### Features
- 🔴🔵 Two-corner voting per bout
- 📊 Animated progress bar (changes as Firestore stream updates)
- 🔢 Live vote counter with rolling number animation
- ❤️ Pulse ring "LIVE" indicator
- Requires Firebase Auth sign-in; guests see a snack bar prompt

---

## Final – Chapters 20-21: Animations

### New animation library
All animation widgets live in one file:
**`lib/animations/ufc_animations.dart`**

### Animation index

| Widget | Type | Where used |
|---|---|---|
| `UfcHero` | **Hero** animation | Athlete card → detail; News card → article |
| `UfcSlideTransitionPage` | **Page transition** (slide+fade) | All route pushes via `_buildFadeSlidePage` |
| `UfcScaleIn` | **Scale** animation | Login screen card pops in |
| `UfcStaggerItem` | **Staggered slide+fade** | Athletes grid, Events list, News grid |
| `UfcAnimatedButton` | **Button scale** press | Events list cards, Prediction vote buttons |
| `UfcShimmer` | **Shimmer loading** skeleton | Home screen while feed loads |
| `UfcLottieLoader` | **Real Lottie JSON** animation | Animation Showcase loader |
| `UfcPulseRing` | **Pulse** animation | Prediction card "live" dot |
| `UfcLogoLoader` | **Red circular** loader | App-wide loading indicator with UFC red styling |
| `UfcAnimatedSwitcher` | **Cross-fade + slide** switcher | Bottom-tab switching |
| `UfcFavBurst` | **Scale burst** | Athlete save/favourite button |
| `UfcSharedAxisTransition` | **Shared axis** concept | Available as utility |
| `UfcAnimatedCounter` | **Slot-machine roll** | Vote counter, showcase counter |

### Where animations appear in the app

#### Hero animations
- **Athletes**: tap any athlete card → image flies to the detail screen header
- **News**: tap any article → cover image flies to the news detail screen

#### Page transitions
- Every route push uses `_buildFadeSlidePage` (slide+fade, 260ms)
- Tab switching uses `UfcAnimatedSwitcher` with cross-fade

#### Stagger animations
- **Events screen**: each event card slides+fades in with 50ms stagger
- **Athletes screen**: each athlete card in grid has 40ms stagger
- **News screen**: each story card has 45ms stagger
- **Event detail bouts**: each bout row staggers as the page loads

#### Loading animations
- **Animation Showcase**: real `UfcLottieLoader` uses `assets/lottie/ufc_octagon_loader.json`
- **Home screen**: shimmer skeleton cards while `HomeFeed` future loads
- **All other screens**: `UfcLogoLoader` red circular indicator while data loads

#### Button & interaction animations
- **Events list**: each `EventCard` is wrapped in `UfcAnimatedButton` (scales 93% on press)
- **Prediction vote buttons**: `UfcAnimatedButton` + `AnimatedContainer` color transition
- **Athlete save button**: `UfcFavBurst` — heart icon bounces and fills with primary color
- **Checkout flow**: `BUY DEMO PASS` opens a safe demo payment flow with package selection, validated card form, animated order review, processing loader, and success confirmation

#### Login
- Login card appears with `UfcScaleIn` using `Curves.easeOutBack` (elastic overshoot)

### Animation Showcase screen
Go to **Settings → ANIMATION SHOWCASE** to see all animations demonstrated interactively:
- Real Lottie JSON loader
- Red circular loading indicator
- Shimmer skeleton
- Scale (with replay button)
- Stagger list (show/hide toggle)
- Button press + animated counter
- Pulse ring
- Favourite heart burst
- Animated switcher
- Slot-machine counter

---

## Checklist

### Chapter 19 (Firebase)
- [x] New Firestore collection (`fight_predictions`)
- [x] Real-time stream (`watchTally`)
- [x] Write / update vote (`castVote`)
- [x] Delete vote (`retractVote`)
- [x] Integrated into EventDetailScreen
- [x] Auth-gated (prompts sign-in if not logged in)

### Chapter 20-21 (Animations)
- [x] Hero animation
- [x] Page transition animation (slide + fade)
- [x] Scale animation
- [x] Staggered list animation
- [x] Button press animation
- [x] Real Lottie animation (`assets/lottie/ufc_octagon_loader.json`)
- [x] Loading animation (red circular loader)
- [x] Shimmer loading skeleton
- [x] Pulse ring animation
- [x] Cross-fade animated switcher
- [x] Favourite burst animation
- [x] Animated counter (slot-machine roll)
- [x] Animated progress bar (in prediction card)
- [x] AnimatedContainer color transition
- [x] Demo checkout/payment flow through `Events -> Event detail -> BUY DEMO PASS`
- [x] Updated Android, iOS, and Web application icons from the supplied UFC logo
