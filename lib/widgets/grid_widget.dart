import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/puzzle_model.dart';
import '../providers/game_provider.dart';

class GridWidget extends StatelessWidget {
  final WordPuzzle puzzle;

  const GridWidget({super.key, required this.puzzle});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (ctx, provider, _) {
        return LayoutBuilder(
          builder: (ctx, constraints) {
            final size = min(constraints.maxWidth, constraints.maxHeight);
            final cellSize = size / puzzle.gridSize;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) {
                final cell = _toCell(d.localPosition, cellSize);
                if (cell != null) provider.startSelection(cell);
              },
              onPanUpdate: (d) {
                final cell = _toCell(d.localPosition, cellSize);
                if (cell != null) provider.extendSelection(cell);
              },
              onPanEnd: (_) => provider.endSelection(),
              child: CustomPaint(
                size: Size(size, size),
                painter: _GridPainter(
                  provider: provider,
                  puzzle: puzzle,
                  cellSize: cellSize,
                ),
              ),
            );
          },
        );
      },
    );
  }

  GridCell? _toCell(Offset pos, double cellSize) {
    final row = (pos.dy / cellSize).floor();
    final col = (pos.dx / cellSize).floor();
    if (row < 0 || row >= puzzle.gridSize || col < 0 || col >= puzzle.gridSize) {
      return null;
    }
    return GridCell(row: row, col: col);
  }
}

// ── Painter ───────────────────────────────────────────────────────────────────

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.provider,
    required this.puzzle,
    required this.cellSize,
  });

  final GameProvider provider;
  final WordPuzzle puzzle;
  final double cellSize;

  static const _highlightColors = [
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
    Color(0xFF84CC16),
    Color(0xFFB45309),
    Color(0xFF6366F1),
  ];

  Offset _center(int row, int col) =>
      Offset((col + 0.5) * cellSize, (row + 0.5) * cellSize);

  void _drawWordLine(Canvas canvas, List<GridCell> cells, Color color, double opacity) {
    if (cells.isEmpty) return;
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = cellSize * 0.75
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (cells.length == 1) {
      canvas.drawCircle(
        _center(cells[0].row, cells[0].col),
        cellSize * 0.38,
        paint..style = PaintingStyle.fill,
      );
      return;
    }
    canvas.drawLine(
      _center(cells.first.row, cells.first.col),
      _center(cells.last.row, cells.last.col),
      paint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // White card background
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ),
      Paint()..color = Colors.white,
    );

    // Found word highlights
    for (final placement in puzzle.placements) {
      final colorIdx = provider.foundWordColorIdx[placement.word];
      if (colorIdx == null) continue;
      _drawWordLine(
        canvas,
        placement.cells,
        _highlightColors[colorIdx % _highlightColors.length],
        0.55,
      );
    }

    // Hint cell glow
    if (provider.hintCells.isNotEmpty) {
      final hintPaint = Paint()
        ..color = Colors.amber.withValues(alpha: 0.45)
        ..style = PaintingStyle.fill;
      for (final cell in provider.hintCells) {
        canvas.drawCircle(_center(cell.row, cell.col), cellSize * 0.42, hintPaint);
      }
    }

    // Current drag selection
    if (provider.selection.isNotEmpty) {
      _drawWordLine(canvas, provider.selection, const Color(0xFFF59E0B), 0.5);
    }

    // Grid lines
    final linePaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 0.8;
    for (int i = 1; i < puzzle.gridSize; i++) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        linePaint,
      );
      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        linePaint,
      );
    }

    // Letters
    final fontSize = cellSize * (puzzle.gridSize <= 8 ? 0.48 : 0.44);
    for (int r = 0; r < puzzle.gridSize; r++) {
      for (int c = 0; c < puzzle.gridSize; c++) {
        final letter = puzzle.grid[r][c];
        final isFound = puzzle.placements.any(
          (p) => provider.foundWords.contains(p.word) && p.cells.contains(GridCell(row: r, col: c)),
        );
        final textStyle = TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: isFound ? Colors.white : const Color(0xFF1F2937),
        );
        final tp = TextPainter(
          text: TextSpan(text: letter, style: textStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        final center = _center(r, c);
        tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => true;
}
