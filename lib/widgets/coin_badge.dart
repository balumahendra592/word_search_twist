import 'package:flutter/material.dart';
import '../services/game_storage.dart';

class CoinBadge extends StatelessWidget {
  final int? coins;

  const CoinBadge({super.key, this.coins});

  @override
  Widget build(BuildContext context) {
    final amount = coins ?? GameStorage.getCoins();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 18),
          const SizedBox(width: 4),
          Text(
            '$amount',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
