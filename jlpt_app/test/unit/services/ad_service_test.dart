import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/services/ad_service.dart';

void main() {
  group('AdService', () {
    group('shouldShowAds', () {
      test('should show ads when not purchased', () {
        final service = AdService(isAdRemoved: false);

        expect(service.shouldShowAds, isTrue);
      });

      test('should not show ads when purchased', () {
        final service = AdService(isAdRemoved: true);

        expect(service.shouldShowAds, isFalse);
      });
    });

    group('shouldShowInterstitial', () {
      test('should show interstitial every 3 sessions', () {
        final service = AdService(isAdRemoved: false);

        expect(service.shouldShowInterstitial(sessionCount: 3), isTrue);
        expect(service.shouldShowInterstitial(sessionCount: 6), isTrue);
        expect(service.shouldShowInterstitial(sessionCount: 9), isTrue);
      });

      test('should not show interstitial on non-3rd sessions', () {
        final service = AdService(isAdRemoved: false);

        expect(service.shouldShowInterstitial(sessionCount: 1), isFalse);
        expect(service.shouldShowInterstitial(sessionCount: 2), isFalse);
        expect(service.shouldShowInterstitial(sessionCount: 4), isFalse);
        expect(service.shouldShowInterstitial(sessionCount: 5), isFalse);
      });

      test('should never show interstitial when ads removed', () {
        final service = AdService(isAdRemoved: true);

        expect(service.shouldShowInterstitial(sessionCount: 3), isFalse);
        expect(service.shouldShowInterstitial(sessionCount: 6), isFalse);
      });

      test('should not show interstitial for session 0', () {
        final service = AdService(isAdRemoved: false);

        expect(service.shouldShowInterstitial(sessionCount: 0), isFalse);
      });
    });

    group('interstitialFrequency', () {
      test('default interstitial frequency should be 3', () {
        expect(AdService.interstitialFrequency, 3);
      });
    });

    group('test ad unit IDs', () {
      test('should have test banner ad unit ID', () {
        expect(AdService.testBannerAdUnitId, isNotEmpty);
      });

      test('should have test interstitial ad unit ID', () {
        expect(AdService.testInterstitialAdUnitId, isNotEmpty);
      });
    });

    group('setAdRemoved', () {
      test('should update ad removal state', () {
        final service = AdService(isAdRemoved: false);
        expect(service.shouldShowAds, isTrue);

        service.setAdRemoved(true);
        expect(service.shouldShowAds, isFalse);
      });

      test('should re-enable ads when set back to false', () {
        final service = AdService(isAdRemoved: true);
        expect(service.shouldShowAds, isFalse);

        service.setAdRemoved(false);
        expect(service.shouldShowAds, isTrue);
      });
    });
  });
}
