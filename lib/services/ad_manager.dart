import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;

  // Test IDs — swap for real AdMob IDs before Play Store upload
  static const String bannerAdUnitId = 'ca-app-pub-3259751381952294/2904880419';
  static const String _interstitialUnitId =
      'ca-app-pub-3259751381952294/9278717071';
  static const String _rewardedUnitId =
      'ca-app-pub-3259751381952294/3513734599';

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
    _loadRewarded();
  }

  // ── Interstitial ────────────────────────────────────────────────────────────
  static void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  static void showInterstitial({void Function()? onDismissed}) {
    final ad = _interstitialAd;
    if (ad == null) {
      onDismissed?.call();
      return;
    }
    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) {
        _loadInterstitial();
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (_, __) {
        _loadInterstitial();
        onDismissed?.call();
      },
    );
    ad.show();
  }

  // ── Rewarded ────────────────────────────────────────────────────────────────
  static void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  static bool get isRewardedReady => _rewardedAd != null;

  static void showRewarded({
    required void Function() onRewarded,
    void Function()? onDismissed,
  }) {
    final ad = _rewardedAd;
    if (ad == null) {
      onDismissed?.call();
      return;
    }
    _rewardedAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) {
        _loadRewarded();
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (_, __) {
        _loadRewarded();
        onDismissed?.call();
      },
    );
    ad.show(onUserEarnedReward: (_, __) => onRewarded());
  }

  static void disposeAds() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
