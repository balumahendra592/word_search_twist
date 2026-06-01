import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/puzzle_repository.dart';
import '../services/game_storage.dart';
import '../widgets/coin_badge.dart';
import 'level_select_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  static const _categoryMeta = [
    (
      name: 'Animals',
      icon: Icons.pets_rounded,
      gradientStart: Color(0xFF065F46),
      gradientEnd: Color(0xFF10B981),
    ),
    (
      name: 'Foods',
      icon: Icons.restaurant_rounded,
      gradientStart: Color(0xFF92400E),
      gradientEnd: Color(0xFFF59E0B),
    ),
    (
      name: 'Sports',
      icon: Icons.sports_soccer_rounded,
      gradientStart: Color(0xFF1E3A8A),
      gradientEnd: Color(0xFF3B82F6),
    ),
    (
      name: 'Nature',
      icon: Icons.park_rounded,
      gradientStart: Color(0xFF115E59),
      gradientEnd: Color(0xFF14B8A6),
    ),
    (
      name: 'Technology',
      icon: Icons.computer_rounded,
      gradientStart: Color(0xFF3B0764),
      gradientEnd: Color(0xFF8B5CF6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Choose Category'),
        actions: const [Padding(padding: EdgeInsets.only(right: 12), child: CoinBadge())],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categoryMeta.length,
        itemBuilder: (ctx, i) {
          final meta = _categoryMeta[i];
          final puzzles = PuzzleRepository.byCategory(meta.name);
          // Fix: use puzzle.id (globally unique) for star lookup
          final completedCount = puzzles
              .where((p) => GameStorage.getLevelStars(p.id) > 0)
              .length;
          final progress = completedCount / puzzles.length;

          return _CategoryCard(
            name: meta.name,
            icon: meta.icon,
            gradientStart: meta.gradientStart,
            gradientEnd: meta.gradientEnd,
            completed: completedCount,
            total: puzzles.length,
            progress: progress,
            delay: i * 80,
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.name,
    required this.icon,
    required this.gradientStart,
    required this.gradientEnd,
    required this.completed,
    required this.total,
    required this.progress,
    required this.delay,
  });

  final String name;
  final IconData icon;
  final Color gradientStart;
  final Color gradientEnd;
  final int completed;
  final int total;
  final double progress;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LevelSelectScreen(category: name),
            ),
          ),
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [gradientStart, gradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '$completed/$total',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .slideX(begin: 0.3, duration: 400.ms, delay: Duration(milliseconds: delay))
        .fadeIn();
  }
}
