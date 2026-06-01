import 'package:flutter/material.dart';
import '../data/puzzle_repository.dart';
import '../services/game_storage.dart';
import '../widgets/coin_badge.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  final String category;

  const LevelSelectScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final puzzles = PuzzleRepository.byCategory(category);
    // Fix: use puzzle.id for stars (globally unique) instead of levelNumber-1
    final completedCount =
        puzzles.where((p) => GameStorage.getLevelStars(p.id) > 0).length;
    final totalStars = puzzles.fold<int>(
      0,
      (sum, p) => sum + GameStorage.getLevelStars(p.id),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: Text(category),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12), child: CoinBadge()),
        ],
      ),
      body: Column(
        children: [
          // Stats row
          Container(
            color: const Color(0xFF7C3AED),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Stat(
                  label: 'Completed',
                  value: '$completedCount/${puzzles.length}',
                ),
                Container(width: 1, height: 32, color: Colors.white30),
                _Stat(
                  label: 'Stars',
                  value: '$totalStars / ${puzzles.length * 3}',
                  icon: Icons.star_rounded,
                ),
              ],
            ),
          ),
          // Level grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: puzzles.length,
              itemBuilder: (ctx, i) {
                final puzzle = puzzles[i];
                // Fix: use puzzle.id for stars, and (levelNumber, category) for unlock
                final stars = GameStorage.getLevelStars(puzzle.id);
                final unlocked = GameStorage.isLevelUnlocked(
                    puzzle.levelNumber, category);
                return _LevelButton(
                  levelNumber: puzzle.levelNumber,
                  stars: stars,
                  unlocked: unlocked,
                  onTap: unlocked
                      ? () => Navigator.push(
                            ctx,
                            MaterialPageRoute(
                              builder: (_) => GameScreen(puzzle: puzzle),
                            ),
                          )
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const _Stat({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (icon != null) Icon(icon, color: Colors.amber, size: 16),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _LevelButton extends StatelessWidget {
  final int levelNumber;
  final int stars;
  final bool unlocked;
  final VoidCallback? onTap;

  const _LevelButton({
    required this.levelNumber,
    required this.stars,
    required this.unlocked,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completed = stars > 0;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: completed
              ? const Color(0xFF7C3AED)
              : unlocked
                  ? Colors.white
                  : const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(14),
          boxShadow: unlocked
              ? [
                  BoxShadow(
                    color: completed
                        ? const Color(0xFF7C3AED).withAlpha(100)
                        : Colors.black.withAlpha(20),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
          border: Border.all(
            color: completed
                ? const Color(0xFF7C3AED)
                : const Color(0xFFD1D5DB),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!unlocked)
              const Icon(Icons.lock_rounded, color: Color(0xFF9CA3AF), size: 18)
            else ...[
              Text(
                '$levelNumber',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: completed ? Colors.white : const Color(0xFF374151),
                ),
              ),
              if (completed)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => Icon(
                      i < stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 10,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
