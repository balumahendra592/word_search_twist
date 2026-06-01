import 'package:shared_preferences/shared_preferences.dart';

class GameStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!_prefs!.containsKey('coins')) {
      await _prefs!.setInt('coins', 80);
    }
    await _prefs!.setInt('session_count', getSessionCount() + 1);
  }

  // ── Per-category level tracking ──────────────────────────────────────────────
  // Fix: use category-specific keys so completing Animals L1 does NOT unlock
  // Foods L2 etc.

  static int getCategoryCompletedLevels(String category) =>
      _prefs!.getInt('cat_completed_${category.toLowerCase()}') ?? 0;

  /// levelNumber is 1-based (1..20).
  static bool isLevelUnlocked(int levelNumber, String category) =>
      levelNumber == 1 ||
      (levelNumber - 1) <= getCategoryCompletedLevels(category);

  /// levelNumber is 1-based. Stores the highest completed level per category.
  static Future<void> completeLevel(int levelNumber, String category) async {
    if (levelNumber > getCategoryCompletedLevels(category)) {
      await _prefs!.setInt(
          'cat_completed_${category.toLowerCase()}', levelNumber);
    }
  }

  // ── Stars & Times — keyed by puzzle ID (globally unique 1–100) ──────────────
  // Fix: previously used levelNumber-1 (0–14) shared across all categories,
  // causing completing Animals L1 to mark Foods/Sports L1 as complete too.

  static int getLevelStars(int puzzleId) =>
      _prefs!.getInt('stars_$puzzleId') ?? 0;

  static int getBestTime(int puzzleId) =>
      _prefs!.getInt('time_$puzzleId') ?? 0;

  static Future<void> saveLevelResult(
      int puzzleId, int hintsUsed, int timeSec) async {
    final stars = hintsUsed == 0 ? 3 : hintsUsed == 1 ? 2 : 1;
    if (stars > getLevelStars(puzzleId)) {
      await _prefs!.setInt('stars_$puzzleId', stars);
    }
    final best = getBestTime(puzzleId);
    if (best == 0 || timeSec < best) {
      await _prefs!.setInt('time_$puzzleId', timeSec);
    }
  }

  // ── Total completed (for home screen) ───────────────────────────────────────
  /// Counts puzzles where stars > 0 across all 100 IDs (20 levels × 5 categories).
  static int getTotalCompletedLevels() {
    int count = 0;
    for (int id = 1; id <= 100; id++) {
      if (getLevelStars(id) > 0) count++;
    }
    return count;
  }

  // ── Coins ────────────────────────────────────────────────────────────────────
  static int getCoins() => _prefs!.getInt('coins') ?? 80;
  static bool canAfford(int amount) => getCoins() >= amount;

  static Future<void> addCoins(int amount) async =>
      await _prefs!.setInt('coins', getCoins() + amount);

  static Future<bool> spendCoins(int amount) async {
    if (!canAfford(amount)) return false;
    await _prefs!.setInt('coins', getCoins() - amount);
    return true;
  }

  // ── Total Score ──────────────────────────────────────────────────────────────
  static int getTotalScore() => _prefs!.getInt('total_score') ?? 0;

  static Future<void> addScore(int points) async =>
      await _prefs!.setInt('total_score', getTotalScore() + points);

  // ── Settings ─────────────────────────────────────────────────────────────────
  static bool isSoundEnabled() => _prefs!.getBool('sound_enabled') ?? true;
  static bool isMusicEnabled() => _prefs!.getBool('music_enabled') ?? true;
  static bool isVibrationEnabled() =>
      _prefs!.getBool('vibration_enabled') ?? true;

  static Future<void> setSoundEnabled(bool v) async =>
      await _prefs!.setBool('sound_enabled', v);
  static Future<void> setMusicEnabled(bool v) async =>
      await _prefs!.setBool('music_enabled', v);
  static Future<void> setVibrationEnabled(bool v) async =>
      await _prefs!.setBool('vibration_enabled', v);

  // ── Session ──────────────────────────────────────────────────────────────────
  static int getSessionCount() => _prefs!.getInt('session_count') ?? 0;

  // ── Reset ────────────────────────────────────────────────────────────────────
  static Future<void> resetAll() async {
    await _prefs!.clear();
    await _prefs!.setInt('coins', 80);
  }
}
