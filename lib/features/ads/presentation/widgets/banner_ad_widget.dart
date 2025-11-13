// features/ads/presentation/widgets/banner_ad_widget.dart
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdWidget extends StatefulWidget {
  final AdSize adSize;
  final bool showBackground;

  const BannerAdWidget({
    super.key,
    required this.adSize,
    this.showBackground = false,
  });

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    if (_isDisposed) return;

    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // Test ID
      size: widget.adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (_isDisposed) {
            ad.dispose();
            return;
          }
          print('✅ Banner Ad loaded successfully');
          setState(() {
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          print('❌ Banner Ad failed to load: $error');
          ad.dispose();
          if (!_isDisposed) {
            setState(() {
              _isLoaded = false;
            });
          }
        },
        onAdOpened: (ad) => print('Banner Ad opened'),
        onAdClosed: (ad) {
          print('Banner Ad closed');
          // Reload ad when closed
          _loadAd();
        },
        onAdImpression: (ad) => print('Banner Ad impression'),
      ),
    )..load();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: widget.adSize.height.toDouble(),
      alignment: Alignment.center,
      decoration: widget.showBackground
          ? BoxDecoration(
              color: Colors.grey[200],
              border: Border.all(color: Colors.grey[300]!),
            )
          : null,
      child: _isLoaded && _bannerAd != null
          ? AdWidget(ad: _bannerAd!)
          : Container(
              height: widget.adSize.height.toDouble(),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
    );
  }
}