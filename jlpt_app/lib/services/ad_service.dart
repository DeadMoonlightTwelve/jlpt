class AdService {
  static const int interstitialFrequency = 3;

  // Google AdMob test ad unit IDs
  static const String testBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  bool _isAdRemoved;

  AdService({required bool isAdRemoved}) : _isAdRemoved = isAdRemoved;

  bool get shouldShowAds => !_isAdRemoved;

  void setAdRemoved(bool removed) {
    _isAdRemoved = removed;
  }

  bool shouldShowInterstitial({required int sessionCount}) {
    if (_isAdRemoved) return false;
    if (sessionCount <= 0) return false;
    return sessionCount % interstitialFrequency == 0;
  }
}
