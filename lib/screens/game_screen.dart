import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../models/puzzle_model.dart';
import '../providers/game_provider.dart';
import '../services/ad_manager.dart';
import '../services/audio_service.dart';
import '../services/game_storage.dart';
import '../widgets/coin_badge.dart';
import '../widgets/grid_widget.dart';
import '../widgets/word_list_tile.dart';
import 'lost_screen.dart';
import 'win_screen.dart';

class GameScreen extends StatefulWidget {
  final WordPuzzle puzzle;

  const GameScreen({super.key, required this.puzzle});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final GameProvider _provider;
  bool _navigated = false;
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _provider = GameProvider();
    _provider.startPuzzle(widget.puzzle);
    _provider.addListener(_onProviderChange);
    AudioService.startBgMusic();
    _loadBanner();
  }

  void _loadBanner() {
    final banner = BannerAd(
      adUnitId: AdManager.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _bannerLoaded = true);
        },
      ),
    )..load();
    _bannerAd = banner;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      AudioService.pauseBgMusic();
    } else if (state == AppLifecycleState.resumed) {
      AudioService.resumeBgMusic();
    }
  }

  void _onProviderChange() {
    if (_navigated || !mounted) return;

    if (_provider.isComplete) {
      _navigated = true;
      AudioService.stopBgMusic();
      Future.microtask(() {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WinScreen(
              puzzle: widget.puzzle,
              hintsUsed: _provider.hintsUsed,
              timeSec: _provider.elapsedSeconds,
            ),
          ),
        );
      });
    } else if (_provider.isTimedOut) {
      _navigated = true;
      AudioService.stopBgMusic();
      Future.microtask(() {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LostScreen(
              puzzle: widget.puzzle,
              foundCount: _provider.foundWords.length,
              totalCount: widget.puzzle.placements.length,
            ),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _provider.removeListener(_onProviderChange);
    _provider.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F3FF),
        appBar: AppBar(
          title: Text('${widget.puzzle.category} · L${widget.puzzle.levelNumber}'),
          actions: [
            Consumer<GameProvider>(
              builder: (_, p, __) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    _TimerBadge(
                      remaining: p.remainingSeconds,
                      limit: p.timeLimit,
                    ),
                    const SizedBox(width: 8),
                    CoinBadge(coins: GameStorage.getCoins()),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Grid
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridWidget(puzzle: widget.puzzle),
                ),
              ),

              // Word chips
              Expanded(
                child: Consumer<GameProvider>(
                  builder: (_, p, __) => SingleChildScrollView(
                    padding: const EdgeInsets.all(10),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: widget.puzzle.placements.map((pl) {
                        return WordListTile(
                          word: pl.word,
                          found: p.foundWords.contains(pl.word),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Hint bar
              _HintBar(provider: _provider),

              // Banner ad
              if (_bannerLoaded && _bannerAd != null)
                SafeArea(
                  top: false,
                  child: SizedBox(
                    height: _bannerAd!.size.height.toDouble(),
                    width: double.infinity,
                    child: AdWidget(ad: _bannerAd!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Timer Badge ───────────────────────────────────────────────────────────────

class _TimerBadge extends StatelessWidget {
  final int remaining;
  final int limit;

  const _TimerBadge({required this.remaining, required this.limit});

  String get _label {
    final m = remaining ~/ 60;
    final s = remaining % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _color {
    final ratio = limit > 0 ? remaining / limit : 1.0;
    if (ratio > 0.5) return Colors.white;
    if (ratio > 0.25) return Colors.amber;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(50),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_rounded, color: _color, size: 16),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hint Bar ──────────────────────────────────────────────────────────────────

class _HintBar extends StatefulWidget {
  final GameProvider provider;

  const _HintBar({required this.provider});

  @override
  State<_HintBar> createState() => _HintBarState();
}

class _HintBarState extends State<_HintBar> {
  bool _busy = false;

  Future<void> _useHint() async {
    if (!GameStorage.canAfford(30)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough coins! Need 30 coins for a hint.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await widget.provider.useHint();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  void _watchAdForHint() {
    if (_busy) return;
    setState(() => _busy = true);
    AdManager.showRewarded(
      onRewarded: () => widget.provider.useHintFree(),
      onDismissed: () {
        if (!mounted) return;
        setState(() => _busy = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final adReady = AdManager.isRewardedReady;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _useHint,
            icon: const Icon(Icons.lightbulb_rounded, size: 18),
            label: const Text('Hint  −30 coins'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF7C3AED),
              side: const BorderSide(color: Color(0xFF7C3AED)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          if (adReady) ...[
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _watchAdForHint,
              icon: const Icon(Icons.play_circle_rounded, size: 18),
              label: const Text('Free Hint'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green.shade700,
                side: BorderSide(color: Colors.green.shade700),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
