import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/puzzle_repository.dart';
import '../models/puzzle_model.dart';
import '../services/ad_manager.dart';
import 'game_screen.dart';

class WinScreen extends StatefulWidget {
  final WordPuzzle puzzle;
  final int hintsUsed;
  final int timeSec;

  const WinScreen({
    super.key,
    required this.puzzle,
    required this.hintsUsed,
    required this.timeSec,
  });

  @override
  State<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends State<WinScreen> {
  // Bug fix: guard against double-tap on Next Level
  bool _navigating = false;

  int get _stars =>
      widget.hintsUsed == 0 ? 3 : widget.hintsUsed == 1 ? 2 : 1;

  String get _timeLabel {
    final m = widget.timeSec ~/ 60;
    final s = widget.timeSec % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final stars = _stars;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B0764), Color(0xFF7C3AED)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Lottie animation
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: Lottie.asset(
                      'assets/animations/win.json',
                      repeat: false,
                    ),
                  ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 16),

                  const Text(
                    'Level Complete!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  Text(
                    '${widget.puzzle.category} · Level ${widget.puzzle.levelNumber}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 24),

                  // Stars
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final earned = i < stars;
                      return Icon(
                        earned ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: earned ? Colors.amber : Colors.white30,
                        size: 56,
                      )
                          .animate(delay: Duration(milliseconds: 500 + i * 150))
                          .scale(duration: 400.ms, curve: Curves.elasticOut);
                    }),
                  ),

                  const SizedBox(height: 24),

                  // Stats card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(
                          icon: Icons.monetization_on_rounded,
                          iconColor: Colors.amber,
                          value: '+${widget.puzzle.coinReward}',
                          label: 'Coins',
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _StatItem(
                          icon: Icons.timer_rounded,
                          iconColor: Colors.white,
                          value: _timeLabel,
                          label: 'Time',
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _StatItem(
                          icon: Icons.lightbulb_rounded,
                          iconColor: Colors.white,
                          value: '${widget.hintsUsed}',
                          label: 'Hints',
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 32),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.popUntil(context, (r) => r.isFirst),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Menu', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _navigating ? null : () => _nextLevel(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Next Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_rounded),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ).animate().slideY(begin: 0.2, duration: 400.ms, delay: 700.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _nextLevel(BuildContext context) {
    if (_navigating) return;
    setState(() => _navigating = true);

    final sameCat = PuzzleRepository.byCategory(widget.puzzle.category);

    if (widget.puzzle.levelNumber >= sameCat.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.puzzle.category} complete! All levels done!'),
          backgroundColor: Colors.amber.shade700,
        ),
      );
      final nav = Navigator.of(context);
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        nav.popUntil((r) => r.isFirst);
      });
      return;
    }

    final nextPuzzle = sameCat[widget.puzzle.levelNumber];
    AdManager.showInterstitial(
      onDismissed: () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => GameScreen(puzzle: nextPuzzle)),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }
}
