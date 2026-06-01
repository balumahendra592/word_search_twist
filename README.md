# Word Search Twist

A polished word-search puzzle game for Android built with Flutter.  
75 levels across 5 categories, full coin economy, AdMob ads, and progressive difficulty.

---

## Features

| Feature | Details |
|---|---|
| **75 Puzzles** | 5 categories × 15 levels, seeded-random grids |
| **8 Directions** | Words hidden horizontally, vertically and diagonally |
| **Countdown Timer** | 2 / 3 / 4 min limits by grid size; triggers Lost screen |
| **3-Star Rating** | Based on hints used (0 hints = 3 stars) |
| **Hint System** | Highlight any unfound word for 3 s — costs 30 coins |
| **Coin Economy** | Start with 80 coins; earn per level, spend on hints |
| **Animations** | Lottie win/lost animations + flutter_animate transitions |
| **Audio** | Found / win / lost SFX + looping background music |
| **Ads** | AdMob banner, interstitial (every 3 levels), rewarded (hint) |
| **Splash Screen** | Animated logo with progress bar |
| **Settings** | Sound, music, vibration toggles; full progress reset |

---

## Project Structure

```
lib/
├── main.dart                    # App entry, init Storage + AdMob, show Splash
├── theme/
│   └── app_theme.dart           # Purple Material 3 theme constants
├── models/
│   └── puzzle_model.dart        # GridCell, WordPlacement, WordPuzzle
├── data/
│   └── puzzle_repository.dart   # 75 puzzles built at startup (seeded RNG)
├── services/
│   ├── game_storage.dart        # SharedPreferences (per-category progress)
│   ├── audio_service.dart       # SFX + background music (audioplayers)
│   └── ad_manager.dart          # AdMob banner / interstitial / rewarded
├── providers/
│   └── game_provider.dart       # Game state: selection, timer, hints, completion
├── widgets/
│   ├── grid_widget.dart         # Drag-to-select grid + CustomPainter overlay
│   ├── word_list_tile.dart      # Animated found/unfound word chip
│   └── coin_badge.dart          # Coin counter widget
└── screens/
    ├── splash_screen.dart       # Animated loading splash (2.2 s)
    ├── home_screen.dart         # Title + Play + Settings + overall progress
    ├── category_screen.dart     # 5 category cards with per-category progress bars
    ├── level_select_screen.dart # 5x3 grid of level buttons with stars/locks
    ├── game_screen.dart         # Main gameplay (countdown, grid, word list, hint)
    ├── win_screen.dart          # Level complete: stars, stats, Next Level
    ├── lost_screen.dart         # Time's Up: progress %, Try Again
    └── settings_screen.dart     # Audio toggles + reset progress
```

---

## Screens & Navigation

```
SplashScreen (2.2 s)
    └─► HomeScreen
            ├─► CategoryScreen
            │       └─► LevelSelectScreen
            │               └─► GameScreen ──► WinScreen ──► GameScreen (next)
            │                             └─► LostScreen ──► GameScreen (retry)
            └─► SettingsScreen
```

---

## Puzzle Categories & Difficulty

| Category | IDs | L1-5 (8x8) | L6-10 (10x10) | L11-15 (12x12) |
|---|---|---|---|---|
| Animals | 1-15 | 3-5 char words | 6-8 char words | 8-10 char words |
| Foods | 16-30 | 3-5 char words | 6-8 char words | 8-10 char words |
| Sports | 31-45 | 3-7 char words | 6-9 char words | 9-12 char words |
| Nature | 46-60 | 3-6 char words | 6-9 char words | 9-11 char words |
| Technology | 61-75 | 3-5 char words | 6-9 char words | 9-12 char words |

**Time limits:** 8x8 = 2 min · 10x10 = 3 min · 12x12 = 4 min

---

## Progress Tracking Fix

Progress is stored **per category** using keys `cat_completed_animals`, etc.  
Stars and best times are keyed by **puzzle ID** (1-75, globally unique).

**Root cause of the cross-category unlock bug:**  
The original code used `levelNumber - 1` (range 0-14) as the SharedPreferences key for  
both stars and completion. Since every category has levels 1-15, completing Animals L1  
wrote to `stars_0` and `completed_levels=1`, which unlocked level 2 in **all** categories.

**Fix:**  
- Stars/times: `stars_{puzzleId}` (e.g., `stars_16` for Foods L1)  
- Completion: `cat_completed_animals`, `cat_completed_foods`, etc.  
- `isLevelUnlocked(levelNumber, category)` checks the category-specific counter

---

## Bug Fixes Applied

| Bug | Fix |
|---|---|
| Cross-category unlock | Per-category completion keys + puzzle-ID star keys |
| Win animation broken | Shapes now wrapped in `"ty":"gr"` group (Lottie spec requirement) |
| Next Level goes to Home | Removed race-condition `isLevelUnlocked` check from WinScreen |
| `isComplete` instant-true | Guard added: `placements.isNotEmpty` before comparing lengths |
| `setState` after dispose | `mounted` checks added in `_HintBar` after every `await` |
| Hint timer crash | `_disposed` flag prevents `notifyListeners()` after `ChangeNotifier.dispose()` |
| Double-tap Next Level | `_navigating` flag in WinScreen/LostScreen prevents duplicate pushes |
| Selection not collapsing | `steps == 0` resets selection to single cell instead of returning early |

---

## Audio Assets Required

Place these files in `assets/sounds/` before release:

| File | Usage |
|---|---|
| `found.mp3` | Word found SFX |
| `win.mp3` | Level complete SFX |
| `lost.mp3` | Time's up SFX |
| `bg_music.mp3` | Looping background music during gameplay |

All audio calls are wrapped in `try/catch` — missing files are silently ignored.

---

## AdMob Setup

Test IDs are pre-filled in `lib/services/ad_manager.dart`.  
Replace before publishing to the Play Store:

```dart
static const String _bannerUnitId       = 'ca-app-pub-XXXX/banner_id';
static const String _interstitialUnitId = 'ca-app-pub-XXXX/interstitial_id';
static const String _rewardedUnitId     = 'ca-app-pub-XXXX/rewarded_id';
```

Also replace the AdMob App ID in `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-YOUR_REAL_APP_ID"/>
```

---

## Build

```bash
flutter pub get
flutter build apk --release
```

Minimum SDK: Flutter default (>= 21).  
NDK: `27.0.12077973` (required by audioplayers + google_mobile_ads).

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `provider` | ^6.1.2 | State management |
| `shared_preferences` | ^2.2.3 | Persistent storage |
| `audioplayers` | ^5.2.1 | SFX + background music |
| `lottie` | ^3.1.0 | Win / lost animations |
| `flutter_animate` | ^4.5.0 | UI micro-animations |
| `google_mobile_ads` | ^4.0.0 | Banner / interstitial / rewarded ads |
