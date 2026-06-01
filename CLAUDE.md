# Word Search Twist — Project Documentation

## Overview

A Flutter word-search puzzle game for Android. Players drag across a letter grid to find hidden words. Five themed categories, each with 20 progressively harder levels. Monetised with Google AdMob (banner, interstitial, rewarded ads).

- **Package:** `word_search_twist`
- **Version:** 1.0.0+1
- **Platform:** Android (primary), Flutter 3.x / Dart ≥ 3.0
- **State management:** `provider` (`ChangeNotifier`)
- **Persistence:** `shared_preferences`

---

## Project Structure

```
lib/
├── main.dart                     # Entry point — init storage, AdMob, lock portrait
├── theme/
│   └── app_theme.dart            # Global MaterialTheme, colour constants
├── models/
│   └── puzzle_model.dart         # GridCell, WordPlacement, WordPuzzle
├── data/
│   └── puzzle_repository.dart    # All word lists + puzzle builder
├── providers/
│   └── game_provider.dart        # Game state: timer, selection, hints, persist
├── services/
│   ├── ad_manager.dart           # AdMob: banner unit ID, interstitial, rewarded
│   ├── audio_service.dart        # Background music + SFX (audioplayers)
│   └── game_storage.dart         # SharedPreferences wrapper (coins, stars, settings)
├── screens/
│   ├── splash_screen.dart        # 2.2 s animated splash → HomeScreen
│   ├── home_screen.dart          # Logo, PLAY button, total progress
│   ├── category_screen.dart      # Category cards with progress bars
│   ├── level_select_screen.dart  # 5×N grid of level buttons (stars, locked state)
│   ├── game_screen.dart          # Main gameplay: grid, word chips, hint bar, banner ad
│   ├── win_screen.dart           # Level complete: stars, stats, interstitial → Next Level
│   ├── lost_screen.dart          # Time's up: progress card, interstitial → Try Again
│   └── settings_screen.dart      # Sound / music / vibration toggles, reset progress
└── widgets/
    ├── grid_widget.dart          # CustomPainter grid — drag selection, highlights, hints
    ├── word_list_tile.dart       # Animated chip: unfound / found / strikethrough
    └── coin_badge.dart           # Coin counter pill shown in all AppBars
```

---

## Data Model

### `puzzle_model.dart`
| Class | Purpose |
|---|---|
| `GridCell(row, col)` | Identifies one cell; used in sets for O(1) lookup |
| `WordPlacement` | Word + start position + direction vector; exposes `cells` list |
| `WordPuzzle` | Immutable puzzle: id, category, levelNumber, gridSize, grid, placements, coinReward |

### `puzzle_repository.dart`
- **5 categories:** Animals, Foods, Sports, Nature, Technology
- **20 levels per category** → 100 puzzles total (IDs 1–100)
- Word lists are 2D const arrays indexed `[category][level - 1]`
- `_build()` places words via 500–1 000 random-placement attempts per word (8 directions), fills remaining cells with random letters, seeds RNG with `id * 31337` for reproducibility
- Grid sizes scale with level:

| Levels | Grid | Words per puzzle |
|---|---|---|
| 1–5 | 10 × 10 | 10 |
| 6–10 | 12 × 12 | 10–12 |
| 11–15 | 14 × 14 | 12–13 |
| 16–20 | 16 × 16 | 13–15 |

---

## Game State — `GameProvider`

Key fields: `_puzzle`, `_foundWords`, `_foundWordColorIdx`, `_selection`, `_hintCells`, `_hintsUsed`, `_isTimedOut`, `_stopwatch`, `_clockTimer`.

| Method | Description |
|---|---|
| `startPuzzle(puzzle)` | Resets all state, starts 1-second tick timer |
| `startSelection / extendSelection / endSelection` | Drag gesture → word match logic |
| `useHint()` | Costs 30 coins; highlights an unfound word for 3 s; increments `hintsUsed` |
| `useHintFree()` | Same highlight but **no coin cost** — called after watching a rewarded ad |
| `_showHintCells(unfound)` | Shared helper used by both hint methods |
| `_persist()` | Saves `completeLevel`, `saveLevelResult`, `addCoins` to SharedPreferences |

**Time limits** (updated to match new grid sizes):
| Grid | Limit |
|---|---|
| 10 × 10 | 3 min (180 s) |
| 12 × 12 | 4 min (240 s) |
| 14 × 14 | 5 min (300 s) |
| 16 × 16 | 6 min (360 s) |

**Star scoring:** 3 stars = 0 hints, 2 stars = 1 hint, 1 star = 2+ hints.

---

## Persistence — `GameStorage`

All data stored via `SharedPreferences`. Keys:

| Key | Type | Description |
|---|---|---|
| `coins` | int | Current coin balance (starts at 80) |
| `cat_completed_<category>` | int | Highest completed level number per category |
| `stars_<puzzleId>` | int | Star rating for each puzzle (1–3) |
| `time_<puzzleId>` | int | Best completion time in seconds |
| `sound_enabled` | bool | Sound effects toggle |
| `music_enabled` | bool | Background music toggle |
| `vibration_enabled` | bool | Vibration toggle |
| `session_count` | int | Incremented on each app launch |
| `total_score` | int | Cumulative score |

**Level unlock logic:** Level N in a category unlocks when `cat_completed_<category> >= N - 1`. Level 1 is always unlocked. Stars are keyed by **puzzle ID** (globally unique 1–100), not level number, to prevent cross-category contamination.

`getTotalCompletedLevels()` scans IDs 1–100.

---

## AdMob Integration — `AdManager`

**Ad unit IDs** (production — set by user, stored in `ad_manager.dart`):
- Banner: `ca-app-pub-3259751381952294/2904880419`
- Interstitial: `ca-app-pub-3259751381952294/9278717071`
- Rewarded: `ca-app-pub-3259751381952294/3513734599`

**AdMob App ID** (Android manifest):
`android/app/src/main/AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`

### Where ads appear

| Ad type | Trigger | Fallback if not loaded |
|---|---|---|
| **Banner** | Bottom of `GameScreen` (loads per-screen, disposed on pop) | Hidden — no placeholder |
| **Interstitial** | "Next Level" button on `WinScreen` | Skips ad, navigates immediately |
| **Interstitial** | "Try Again" button on `LostScreen` | Skips ad, navigates immediately |
| **Rewarded** | "Free Hint" button in `_HintBar` (visible only when ad is ready) | Button hidden |

### `AdManager` API
```dart
AdManager.initialize()                        // call once in main()
AdManager.showInterstitial({onDismissed})     // navigate in onDismissed callback
AdManager.showRewarded({onRewarded, onDismissed}) // onRewarded() = grant free hint
AdManager.isRewardedReady                     // bool — controls "Free Hint" visibility
AdManager.bannerAdUnitId                      // const — used by GameScreen to build BannerAd
```

Ads reload automatically in `fullScreenContentCallback.onAdDismissedFullScreenContent` and `onAdFailedToShowFullScreenContent`.

---

## Screen Flow

```
SplashScreen (2.2 s)
  └─► HomeScreen
        └─► CategoryScreen
              └─► LevelSelectScreen
                    └─► GameScreen ──► WinScreen ──► GameScreen (next)
                                  └─► LostScreen ──► GameScreen (retry)
                                                └─► HomeScreen (menu)
```

Navigation is always `Navigator.push` / `pushReplacement`; "Menu" buttons use `popUntil(isFirst)`.

---

## Dependencies

| Package | Version | Use |
|---|---|---|
| `google_mobile_ads` | ^4.0.0 | AdMob banner / interstitial / rewarded |
| `provider` | ^6.1.2 | `GameProvider` ChangeNotifier |
| `shared_preferences` | ^2.2.3 | All game persistence |
| `audioplayers` | ^5.2.1 | Background music + SFX |
| `lottie` | ^3.1.0 | Win / lost animations |
| `flutter_animate` | ^4.5.0 | Screen entry animations |

---

## Assets

```
assets/animations/
  win.json      # Lottie — shown on WinScreen
  lost.json     # Lottie — shown on LostScreen (falls back to icon on error)
assets/sounds/
  (audio files used by AudioService)
```

---

## Known Minor Issues / TODOs

1. **`CategoryScreen` stale level count** — The `_categoryMeta` description strings don't need to reference a level count, but any hardcoded "15 levels" copy should be verified.
2. **Home screen `getTotalCompletedLevels()`** — Scans IDs 1–100 synchronously on every build; fine for now but consider caching if startup performance degrades.
3. **`withOpacity` deprecation** — 14 uses of the deprecated `.withOpacity()` exist across `grid_widget.dart`, `win_screen.dart`, `category_screen.dart`, `home_screen.dart`, `settings_screen.dart`, `coin_badge.dart`, `word_list_tile.dart`. Replace with `.withValues(alpha: ...)` before next major Flutter upgrade.
4. **`puzzle_model.dart` parameter naming** — `operator ==` uses parameter `o` instead of `other` (lint info `avoid_renaming_method_parameters`).
5. **Level 2 Sports** — Contains `'LFT'` which was fixed to `'LOB'`.
6. **Duplicate `WOLVERINE`** — Appeared in both Animals level 12 and level 13; level 13 entry replaced with `'KOOKABURRA'`.
7. **`game_provider.dart` `_hintsUsed` affects star rating** — Using a free hint (rewarded ad) still increments `_hintsUsed`. If you want rewarded hints to not penalise star rating, add a separate `_rewardedHintsUsed` counter and exclude it from the star calculation.

---

## Before Play Store Release

- [ ] Verify all 3 AdMob unit IDs in `ad_manager.dart` are production IDs
- [ ] Update `APPLICATION_ID` in `android/app/src/main/AndroidManifest.xml`
- [ ] Set `debugShowCheckedModeBanner: false` in `main.dart` (already done)
- [ ] Bump version in `pubspec.yaml`
- [ ] Run `flutter build apk --release` or `flutter build appbundle --release`
- [ ] Test on a physical device — AdMob test ads require the device to be registered or use test IDs
