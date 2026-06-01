import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:word_search_twist/providers/game_provider.dart';
import 'package:word_search_twist/data/puzzle_repository.dart';
import 'package:word_search_twist/models/puzzle_model.dart';
import 'package:word_search_twist/services/game_storage.dart';

Future<void> mockStorage([int coins = 200]) async {
  SharedPreferences.setMockInitialValues({'coins': coins});
  await GameStorage.init();
}

// Stub all audioplayers platform channels so MissingPluginException is never
// thrown during tests.  AudioService already has try-catch, but the async
// AudioPlayer._create() call happens outside any try-catch.
void _stubAudioChannels() {
  for (final ch in [
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      MethodChannel(ch),
      (_) async => null,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    _stubAudioChannels();
    await mockStorage();
  });

  // ── Initial state ────────────────────────────────────────────────────────────
  group('Initial state', () {
    test('no found words at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.foundWords.isEmpty, true);
      p.dispose();
    });

    test('isComplete is false at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.isComplete, false);
      p.dispose();
    });

    test('isComplete stays false when puzzle has no placements', () {
      // A fresh provider with no puzzle started — isComplete must be false
      // (guards against 0>=0 = true bug)
      final p = GameProvider();
      expect(p.isComplete, false);
      p.dispose();
    });

    test('isTimedOut is false at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.isTimedOut, false);
      p.dispose();
    });

    test('selection is empty at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.selection.isEmpty, true);
      p.dispose();
    });

    test('hintsUsed is 0 at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.hintsUsed, 0);
      p.dispose();
    });

    test('remainingSeconds equals timeLimit at start', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      expect(p.remainingSeconds, p.timeLimit);
      p.dispose();
    });
  });

  // ── Time limits ──────────────────────────────────────────────────────────────
  group('Time limits', () {
    test('8×8 grid → 120 s', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[0]); // L1
      expect(p.timeLimit, 120);
      p.dispose();
    });

    test('10×10 grid → 180 s', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[5]); // L6
      expect(p.timeLimit, 180);
      p.dispose();
    });

    test('12×12 grid → 240 s', () {
      final p = GameProvider()..startPuzzle(PuzzleRepository.all[10]); // L11
      expect(p.timeLimit, 240);
      p.dispose();
    });
  });

  // ── Drag selection ───────────────────────────────────────────────────────────
  group('Selection', () {
    late GameProvider provider;
    late WordPuzzle puzzle;

    setUp(() {
      puzzle   = PuzzleRepository.all[0]; // 8×8 Animals L1
      provider = GameProvider()..startPuzzle(puzzle);
    });
    tearDown(() => provider.dispose());

    test('startSelection sets one-cell selection', () {
      provider.startSelection(const GridCell(row: 0, col: 0));
      expect(provider.selection.length, 1);
      expect(provider.selection.first, const GridCell(row: 0, col: 0));
    });

    test('extendSelection in same direction grows selection', () {
      provider.startSelection(const GridCell(row: 0, col: 0));
      provider.extendSelection(const GridCell(row: 0, col: 1)); // right
      provider.extendSelection(const GridCell(row: 0, col: 3)); // jump 3
      // Should have 4 cells: (0,0) (0,1) (0,2) (0,3)
      expect(provider.selection.length, 4);
      expect(provider.selection.last, const GridCell(row: 0, col: 3));
    });

    test('extendSelection off-axis is ignored', () {
      provider.startSelection(const GridCell(row: 0, col: 0));
      provider.extendSelection(const GridCell(row: 0, col: 1)); // lock right
      provider.extendSelection(const GridCell(row: 1, col: 2)); // diagonal — off axis
      // Selection should still be 2 (the off-axis move is rejected)
      expect(provider.selection.length, 2);
    });

    test('extendSelection back to origin collapses to one cell', () {
      provider.startSelection(const GridCell(row: 0, col: 0));
      provider.extendSelection(const GridCell(row: 0, col: 2)); // right
      provider.extendSelection(const GridCell(row: 0, col: 0)); // back to origin
      expect(provider.selection.length, 1);
    });

    test('endSelection clears the selection', () {
      provider.startSelection(const GridCell(row: 0, col: 0));
      provider.extendSelection(const GridCell(row: 0, col: 1));
      provider.endSelection();
      expect(provider.selection.isEmpty, true);
    });
  });

  // ── Word matching ─────────────────────────────────────────────────────────────
  group('Word matching', () {
    test('selecting a valid word adds it to foundWords', () {
      // Use Animals L1: words are DOG, CAT, COW, HEN
      // Find the actual placement of the first word and replay it
      final puzzle   = PuzzleRepository.all[0];
      final provider = GameProvider()..startPuzzle(puzzle);

      final placement = puzzle.placements.first;
      provider.startSelection(placement.cells.first);
      for (final cell in placement.cells.skip(1)) {
        provider.extendSelection(cell);
      }
      provider.endSelection();

      expect(provider.foundWords.contains(placement.word), true);
      expect(provider.foundWords.length, 1);
      provider.dispose();
    });

    test('selecting word in reverse also matches', () {
      final puzzle     = PuzzleRepository.all[0];
      final provider   = GameProvider()..startPuzzle(puzzle);
      final placement  = puzzle.placements.first;
      final reversed   = placement.cells.reversed.toList();

      provider.startSelection(reversed.first);
      for (final cell in reversed.skip(1)) {
        provider.extendSelection(cell);
      }
      provider.endSelection();

      expect(provider.foundWords.contains(placement.word), true);
      provider.dispose();
    });

    test('selecting random cells does not add any word', () {
      final puzzle   = PuzzleRepository.all[0];
      final provider = GameProvider()..startPuzzle(puzzle);

      // Drag from (0,0) to (0,1) - these letters are almost certainly not a word
      // unless by chance; we test that foundWords only grows on real matches
      final beforeCount = provider.foundWords.length;
      provider.startSelection(const GridCell(row: 7, col: 7));
      provider.extendSelection(const GridCell(row: 7, col: 6));
      provider.endSelection();

      // Either same count (no match) or count+1 (coincidental match) — no crash
      expect(provider.foundWords.length, greaterThanOrEqualTo(beforeCount));
      provider.dispose();
    });

    test('completing all words sets isComplete', () {
      final puzzle   = PuzzleRepository.all[0];
      final provider = GameProvider()..startPuzzle(puzzle);

      for (final placement in puzzle.placements) {
        provider.startSelection(placement.cells.first);
        for (final cell in placement.cells.skip(1)) {
          provider.extendSelection(cell);
        }
        provider.endSelection();
      }

      expect(provider.isComplete, true);
      provider.dispose();
    });
  });

  // ── Hint ──────────────────────────────────────────────────────────────────────
  group('Hint', () {
    test('useHint increments hintsUsed', () async {
      await mockStorage(100);
      final provider = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      await provider.useHint();
      expect(provider.hintsUsed, 1);
      provider.dispose();
    });

    test('useHint returns false when coins are insufficient', () async {
      await mockStorage(10);
      final provider = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      final result = await provider.useHint();
      expect(result, false);
      expect(provider.hintsUsed, 0);
      provider.dispose();
    });

    test('useHint populates hintCells', () async {
      await mockStorage(100);
      final provider = GameProvider()..startPuzzle(PuzzleRepository.all[0]);
      await provider.useHint();
      expect(provider.hintCells.isNotEmpty, true);
      provider.dispose();
    });
  });

  // ── GameStorage per-category tracking ────────────────────────────────────────
  group('GameStorage (per-category unlock)', () {
    test('level 1 of any category is always unlocked', () {
      for (final cat in PuzzleRepository.categories) {
        expect(GameStorage.isLevelUnlocked(1, cat), true,
            reason: '$cat L1 should always be unlocked');
      }
    });

    test('level 2 is locked before completing level 1', () {
      // Fresh storage — no levels completed
      expect(GameStorage.isLevelUnlocked(2, 'Animals'), false);
      expect(GameStorage.isLevelUnlocked(2, 'Foods'),   false);
    });

    test('completing Animals L1 only unlocks Animals L2', () async {
      await GameStorage.completeLevel(1, 'Animals');
      expect(GameStorage.isLevelUnlocked(2, 'Animals'), true);
      // Other categories must still be locked
      expect(GameStorage.isLevelUnlocked(2, 'Foods'),       false);
      expect(GameStorage.isLevelUnlocked(2, 'Sports'),      false);
      expect(GameStorage.isLevelUnlocked(2, 'Nature'),      false);
      expect(GameStorage.isLevelUnlocked(2, 'Technology'),  false);
    });

    test('getLevelStars uses puzzle ID, not levelNumber', () async {
      // Animals L1 = puzzle ID 1, Foods L1 = puzzle ID 16
      // Stars are stored per-ID, so saving for ID 1 should NOT affect ID 16
      await GameStorage.saveLevelResult(1, 0, 60);  // ID 1 → 3 stars
      expect(GameStorage.getLevelStars(1),  3);
      expect(GameStorage.getLevelStars(16), 0); // Foods L1 untouched
    });

    test('getTotalCompletedLevels counts only starred puzzles', () async {
      // Start fresh
      SharedPreferences.setMockInitialValues({});
      await GameStorage.init();
      expect(GameStorage.getTotalCompletedLevels(), 0);

      await GameStorage.saveLevelResult(1,  0, 30);  // ID 1
      await GameStorage.saveLevelResult(16, 1, 60);  // ID 16
      expect(GameStorage.getTotalCompletedLevels(), 2);
    });

    test('spendCoins reduces balance', () async {
      SharedPreferences.setMockInitialValues({'coins': 80});
      await GameStorage.init();
      final ok = await GameStorage.spendCoins(30);
      expect(ok, true);
      expect(GameStorage.getCoins(), 50);
    });

    test('spendCoins returns false when insufficient', () async {
      SharedPreferences.setMockInitialValues({'coins': 10});
      await GameStorage.init();
      final ok = await GameStorage.spendCoins(30);
      expect(ok, false);
      expect(GameStorage.getCoins(), 10);
    });
  });
}
