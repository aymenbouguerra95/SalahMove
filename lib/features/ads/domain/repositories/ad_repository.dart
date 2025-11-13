import 'package:google_mobile_ads/google_mobile_ads.dart';

abstract class AdRepository {
  Future<void> initializeAds();
  BannerAd getBannerAd(String adUnitId, AdSize adSize);
  Future<void> loadBannerAd(BannerAd bannerAd);
  void disposeAd(BannerAd bannerAd);
}