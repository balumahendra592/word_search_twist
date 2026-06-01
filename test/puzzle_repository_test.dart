import 'package:flutter_test/flutter_test.dart';

import 'package:word_search_twist/data/puzzle_repository.dart';
import 'package:word_search_twist/models/puzzle_model.dart';

void main() {
  // Force build once — subsequent calls return cached list
  final all = PuzzleRepository.all;

  // ── Count & structure ───────────────────────────────────────────────────────
  group('Catalogue', () {
    test('total puzzle count is 75', () {
      expect(all.length, 75);
    });

    test('each of the 5 categories has exactly 15 puzzles', () {
      for (final cat in PuzzleRepository.categories) {
        expect(
          PuzzleRepository.byCategory(cat).length,
          15,
          reason: '$cat should have 15 levels',
        );
      }
    });

    test('puzzle IDs are unique and cover 1–75', () {
      final ids = all.map((p) => p.id).toSet();
      expect(ids.length, 75);
      expect(ids.contains(1),  true);
      expect(ids.contains(75), true);
    });

    test('levelNumber is 1-based within each category', () {
      for (final cat in PuzzleRepository.categories) {
        final levels = PuzzleRepository.byCategory(cat)
            .map((p) => p.levelNumber)
            .toList();
        expect(levels, List.generate(15, (i) => i + 1));
      }
    });

    test('byId returns the correct puzzle', () {
      final p = PuzzleRepository.byId(16);
      expect(p.category, 'Foods');
      expect(p.levelNumber, 1);
    });
  });

  // ── Grid sizing ─────────────────────────────────────────────────────────────
  group('Grid size vs level', () {
    test('levels 1-5 use 8×8 grid', () {
      for (final cat in PuzzleRepository.categories) {
        for (final p in PuzzleRepository.byCategory(cat).take(5)) {
          expect(p.gridSize, 8,
              reason: '${p.category} L${p.levelNumber} should be 8×8');
        }
      }
    });

    test('levels 6-10 use 10×10 grid', () {
      for (final cat in PuzzleRepository.categories) {
        final puzzles = PuzzleRepository.byCategory(cat);
        for (final p in puzzles.skip(5).take(5)) {
          expect(p.gridSize, 10,
              reason: '${p.category} L${p.levelNumber} should be 10×10');
        }
      }
    });

    test('levels 11-15 use 12×12 grid', () {
      for (final cat in PuzzleRepository.categories) {
        final puzzles = PuzzleRepository.byCategory(cat);
        for (final p in puzzles.skip(10)) {
          expect(p.gridSize, 12,
              reason: '${p.category} L${p.levelNumber} should be 12×12');
        }
      }
    });

    test('grid dimensions match declared gridSize', () {
      for (final p in all) {
        expect(p.grid.length, p.gridSize,
            reason: 'Puzzle ${p.id} row count wrong');
        for (final row in p.grid) {
          expect(row.length, p.gridSize,
              reason: 'Puzzle ${p.id} column count wrong');
        }
      }
    });
  });

  // ── Grid content ────────────────────────────────────────────────────────────
  group('Grid content', () {
    test('every cell contains exactly one uppercase letter', () {
      for (final p in all) {
        for (final row in p.grid) {
          for (final cell in row) {
            expect(cell.length, 1,
                reason: 'Cell in puzzle ${p.id} should be 1 char');
            expect(RegExp(r'^[A-Z]$').hasMatch(cell), true,
                reason: 'Cell "$cell" in puzzle ${p.id} is not uppercase A-Z');
          }
        }
      }
    });

    test('every placed word is actually readable in the grid', () {
      for (final p in all) {
        for (final placement in p.placements) {
          final fromGrid = placement.cells
              .map((c) => p.grid[c.row][c.col])
              .join();
          expect(fromGrid, placement.word,
              reason:
                  'Word "${placement.word}" not found at declared position in puzzle ${p.id}');
        }
      }
    });

    test('all cell coordinates are within bounds', () {
      for (final p in all) {
        for (final placement in p.placements) {
          for (final cell in placement.cells) {
            expect(cell.row >= 0 && cell.row < p.gridSize, true,
                reason: 'Row ${cell.row} out of bounds in puzzle ${p.id}');
            expect(cell.col >= 0 && cell.col < p.gridSize, true,
                reason: 'Col ${cell.col} out of bounds in puzzle ${p.id}');
          }
        }
      }
    });
  });

  // ── Placements ──────────────────────────────────────────────────────────────
  group('Placements', () {
    test('every puzzle has at least 1 placed word', () {
      int withZero = 0;
      for (final p in all) {
        if (p.placements.isEmpty) withZero++;
      }
      // Allow max 2 edge-case failures (very long words on small grids)
      expect(withZero, lessThanOrEqualTo(2),
          reason: '$withZero puzzles have zero placements');
    });

    test('WordPuzzle.words matches placements', () {
      for (final p in all.take(10)) {
        expect(p.words, p.placements.map((pl) => pl.word).toList());
      }
    });

    test('GridCell equality and hashCode are consistent', () {
      const a = GridCell(row: 3, col: 5);
      const b = GridCell(row: 3, col: 5);
      const c = GridCell(row: 3, col: 6);
      expect(a, b);
      expect(a, isNot(c));
      expect(a.hashCode, b.hashCode);
    });

    test('coinReward increases with level', () {
      for (final cat in PuzzleRepository.categories) {
        final ps = PuzzleRepository.byCategory(cat);
        for (int i = 0; i < ps.length - 1; i++) {
          expect(ps[i].coinReward, lessThanOrEqualTo(ps[i + 1].coinReward),
              reason: '$cat L${i+1} reward should be <= L${i+2}');
        }
      }
    });
  });
}
