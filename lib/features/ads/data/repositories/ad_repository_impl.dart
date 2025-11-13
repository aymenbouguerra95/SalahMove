import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../datasources/ad_datasource.dart';
import '../../domain/repositories/ad_repository.dart';

class AdRepositoryImpl implements AdRepository {
  final AdDataSource dataSource;

  AdRepositoryImpl({required this.dataSource});

  @override
  Future<void> initializeAds() async {
    await dataSource.initialize();
  }

  @override
  BannerAd getBannerAd(String adUnitId, AdSize adSize) {
    return dataSource.createBannerAd(adUnitId, adSize);
  }

  @override
  Future<void> loadBannerAd(BannerAd bannerAd) async {
    await bannerAd.load();
  }

  @override
  void disposeAd(BannerAd bannerAd) {
    bannerAd.dispose();
  }
}