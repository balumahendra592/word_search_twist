import 'package:flutter/material.dart';

class WordListTile extends StatelessWidget {
  final String word;
  final bool found;

  const WordListTile({super.key, required this.word, required this.found});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: found ? const Color(0xFF7C3AED) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: found ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
        ),
        boxShadow: found
            ? [
                BoxShadow(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Text(
        word,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: found ? Colors.white : const Color(0xFF374151),
          decoration: found ? TextDecoration.lineThrough : null,
          decorationColor: Colors.white,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
