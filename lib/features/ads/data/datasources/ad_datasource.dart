import 'package:google_mobile_ads/google_mobile_ads.dart';

abstract class AdDataSource {
  Future<void> initialize();
  BannerAd createBannerAd(String adUnitId, AdSize adSize);
  InterstitialAd createInterstitialAd(String adUnitId);
  RewardedAd createRewardedAd(String adUnitId);
}

class AdDataSourceImpl implements AdDataSource {
  @override
  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    // Optional: Request configuration (for testing)
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        testDeviceIds: ['YOUR_TEST_DEVICE_ID'], // Add your test device ID
      ),
    );
  }

  @override
  BannerAd createBannerAd(String adUnitId, AdSize adSize) {
    return BannerAd(
      adUnitId: adUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => print('Banner ad loaded: $adUnitId'),
        onAdFailedToLoad: (ad, error) {
          print('Banner ad failed to load: $adUnitId, error: $error');
          ad.dispose();
        },
      ),
    );
  }

  @override
  InterstitialAd createInterstitialAd(String adUnitId) {
    // Implementation for interstitial ads
    throw UnimplementedError('Interstitial ads not implemented yet');
  }

  @override
  RewardedAd createRewardedAd(String adUnitId) {
    // Implementation for rewarded ads
    throw UnimplementedError('Rewarded ads not implemented yet');
  }
}