import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../domain/models/ad_unit.dart';
import '../../domain/repositories/ad_repository.dart';

class AdViewModel extends ChangeNotifier {
  final AdRepository _adRepository;
  
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool _isInitialized = false;
  String? _error;

  BannerAd? get bannerAd => _bannerAd;
  bool get isBannerAdLoaded => _isBannerAdLoaded;
  bool get isInitialized => _isInitialized;
  String? get error => _error;

  AdViewModel({required AdRepository adRepository}) : _adRepository = adRepository;

  // Initialize AdMob
  Future<void> initializeAds() async {
    try {
      await _adRepository.initializeAds();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to initialize ads: $e';
      notifyListeners();
    }
  }

  // Load banner ad
  Future<void> loadBannerAd({AdSize adSize = AdSize.banner}) async {
    if (!_isInitialized) {
      await initializeAds();
    }

    try {
      // Dispose previous ad if exists
      _bannerAd?.dispose();

      // Create new banner ad
      _bannerAd = BannerAd(
        adUnitId: AdUnit.test.bannerAdUnitId,
        size: adSize,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            _isBannerAdLoaded = true;
            notifyListeners();
            print('✅ Banner ad loaded successfully');
          },
          onAdFailedToLoad: (ad, error) {
            _isBannerAdLoaded = false;
            _error = 'Failed to load banner ad: $error';
            notifyListeners();
            print('❌ Banner ad failed: $error');
            ad.dispose();
          },
        ),
        request: AdRequest(),
      );

      // Load the ad
      await _adRepository.loadBannerAd(_bannerAd!);
      
    } catch (e) {
      _error = 'Error loading banner ad: $e';
      notifyListeners();
    }
  }

  // Dispose ad when not needed
  void disposeAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isBannerAdLoaded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    disposeAd();
    super.dispose();
  }
}