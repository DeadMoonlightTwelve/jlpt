import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_app/features/common/widgets/banner_ad_widget.dart';

void main() {
  group('BannerAdWidget', () {
    testWidgets('should display placeholder when showAd is true',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                BannerAdWidget(showAd: true),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(BannerAdWidget), findsOneWidget);
      expect(find.text('광고'), findsOneWidget);
    });

    testWidgets('should not display anything when showAd is false',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                BannerAdWidget(showAd: false),
              ],
            ),
          ),
        ),
      );

      expect(find.text('광고'), findsNothing);
    });
  });
}
