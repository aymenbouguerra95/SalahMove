class AdUnit {
  final String bannerAdUnitId;
  final String interstitialAdUnitId;
  final String rewardedAdUnitId;

  const AdUnit({
    required this.bannerAdUnitId,
    required this.interstitialAdUnitId,
    required this.rewardedAdUnitId,
  });

  // Test Ad Units (use these for development)
  static const test = AdUnit(
    bannerAdUnitId: 'ca-app-pub-3940256099942544/6300978111',
    interstitialAdUnitId: 'ca-app-pub-3940256099942544/1033173712',
    rewardedAdUnitId: 'ca-app-pub-3940256099942544/5224354917',
  );

  // Production Ad Units (replace with your actual IDs later)
  static const production = AdUnit(
    bannerAdUnitId: 'your-production-banner-id',
    interstitialAdUnitId: 'your-production-interstitial-id',
    rewardedAdUnitId: 'your-production-rewarded-id',
  );
}