import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/puzzle_model.dart';
import '../services/audio_service.dart';
import '../services/game_storage.dart';

class GameProvider extends ChangeNotifier {
  WordPuzzle? _puzzle;
  final Set<String> _foundWords = {};
  final Map<String, int> _foundWordColorIdx = {};
  List<GridCell> _selection = [];
  bool _isSelecting = false;
  final _stopwatch = Stopwatch();
  Timer? _clockTimer;
  Timer? _hintTimer;
  int _hintsUsed = 0;
  Set<GridCell> _hintCells = {};
  bool _disposed = false;
  bool _isTimedOut = false;

  // ── Getters ───────────────────────────────────────────────────────────────

  WordPuzzle? get puzzle => _puzzle;
  Set<String> get foundWords => Set.unmodifiable(_foundWords);
  Map<String, int> get foundWordColorIdx => Map.unmodifiable(_foundWordColorIdx);
  List<GridCell> get selection => List.unmodifiable(_selection);
  Set<GridCell> get hintCells => Set.unmodifiable(_hintCells);
  int get elapsedSeconds => _stopwatch.elapsed.inSeconds;
  int get hintsUsed => _hintsUsed;
  bool get isTimedOut => _isTimedOut;

  /// Time limit (seconds) based on grid size.
  int get timeLimit {
    if (_puzzle == null) return 180;
    return switch (_puzzle!.gridSize) {
      10 => 180,
      12 => 240,
      14 => 300,
      _ => 360, // 16×16
    };
  }

  /// Seconds remaining (counts down from timeLimit to 0).
  int get remainingSeconds => (timeLimit - elapsedSeconds).clamp(0, timeLimit);

  /// Bug fix: guard against empty placements so game never auto-completes.
  bool get isComplete =>
      _puzzle != null &&
      _puzzle!.placements.isNotEmpty &&
      _foundWords.length >= _puzzle!.placements.length;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  void startPuzzle(WordPuzzle puzzle) {
    _puzzle = puzzle;
    _foundWords.clear();
    _foundWordColorIdx.clear();
    _selection = [];
    _hintCells = {};
    _hintsUsed = 0;
    _isTimedOut = false;
    _disposed = false;
    _stopwatch
      ..reset()
      ..start();
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      if (isComplete || _isTimedOut) return;
      // Check time limit
      if (elapsedSeconds >= timeLimit) {
        _isTimedOut = true;
        _stopwatch.stop();
        _clockTimer?.cancel();
        AudioService.playLost();
        notifyListeners();
        return;
      }
      notifyListeners();
    });
  }

  // ── Drag selection ────────────────────────────────────────────────────────

  void startSelection(GridCell cell) {
    if (isComplete || _isTimedOut) return;
    _isSelecting = true;
    _selection = [cell];
    notifyListeners();
  }

  void extendSelection(GridCell cell) {
    if (!_isSelecting || _puzzle == null || _selection.isEmpty) return;
    if (_selection.length == 1) {
      if (cell == _selection[0]) return;
      final dr = cell.row - _selection[0].row;
      final dc = cell.col - _selection[0].col;
      if (dr.abs() > 1 || dc.abs() > 1) return;
      _selection = [_selection[0], cell];
      notifyListeners();
      return;
    }

    final dr = _selection[1].row - _selection[0].row;
    final dc = _selection[1].col - _selection[0].col;
    final diffR = cell.row - _selection[0].row;
    final diffC = cell.col - _selection[0].col;

    int steps;
    if (dr == 0 && dc == 0) return;
    if (dr == 0) {
      if (diffR != 0) return;
      if (diffC % dc != 0) return;
      steps = diffC ~/ dc;
    } else if (dc == 0) {
      if (diffC != 0) return;
      if (diffR % dr != 0) return;
      steps = diffR ~/ dr;
    } else {
      if (diffR % dr != 0 || diffC % dc != 0) return;
      final sr = diffR ~/ dr;
      final sc = diffC ~/ dc;
      if (sr != sc) return;
      steps = sr;
    }

    // Bug fix: collapse to single cell when user drags back to origin
    if (steps == 0) {
      _selection = [_selection[0]];
      notifyListeners();
      return;
    }
    if (steps < 0 || steps >= _puzzle!.gridSize) return;

    _selection = List.generate(
      steps + 1,
      (i) => GridCell(
        row: _selection[0].row + dr * i,
        col: _selection[0].col + dc * i,
      ),
    );
    notifyListeners();
  }

  void endSelection() {
    if (!_isSelecting || _puzzle == null) return;
    _isSelecting = false;

    if (_selection.length >= 2) {
      final letters =
          _selection.map((c) => _puzzle!.grid[c.row][c.col]).join();
      final reversed = String.fromCharCodes(letters.codeUnits.reversed);

      String? matched;
      for (final p in _puzzle!.placements) {
        if (!_foundWords.contains(p.word) &&
            (p.word == letters || p.word == reversed)) {
          matched = p.word;
          break;
        }
      }

      if (matched != null) {
        _foundWordColorIdx[matched] = _foundWords.length;
        _foundWords.add(matched);
        AudioService.playFound();
        if (isComplete) {
          _stopwatch.stop();
          _clockTimer?.cancel();
          AudioService.playWin();
          _persist();
        }
      }
    }

    _selection = [];
    notifyListeners();
  }

  // ── Hint ──────────────────────────────────────────────────────────────────

  Future<bool> useHint() async {
    if (_puzzle == null || _isTimedOut || isComplete) return false;
    if (!GameStorage.canAfford(30)) return false;

    final unfound =
        _puzzle!.placements.where((p) => !_foundWords.contains(p.word)).toList();
    if (unfound.isEmpty) return false;

    await GameStorage.spendCoins(30);
    _hintsUsed++;
    _showHintCells(unfound);
    return true;
  }

  /// Hint granted by watching a rewarded ad — no coin cost.
  void useHintFree() {
    if (_puzzle == null || _isTimedOut || isComplete) return;
    final unfound =
        _puzzle!.placements.where((p) => !_foundWords.contains(p.word)).toList();
    if (unfound.isEmpty) return;
    _hintsUsed++;
    _showHintCells(unfound);
  }

  void _showHintCells(List<WordPlacement> unfound) {
    final placement = unfound[DateTime.now().millisecond % unfound.length];
    _hintCells = Set.of(placement.cells);
    notifyListeners();

    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (_disposed) return;
      _hintCells = {};
      notifyListeners();
    });
  }

  // ── Private ───────────────────────────────────────────────────────────────

  Future<void> _persist() async {
    if (_puzzle == null) return;
    await GameStorage.completeLevel(_puzzle!.levelNumber, _puzzle!.category);
    await GameStorage.saveLevelResult(
        _puzzle!.id, _hintsUsed, elapsedSeconds);
    await GameStorage.addCoins(_puzzle!.coinReward);
  }

  @override
  void dispose() {
    _disposed = true;
    _clockTimer?.cancel();
    _hintTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }
}
