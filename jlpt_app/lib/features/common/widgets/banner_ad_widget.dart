import 'package:flutter/material.dart';

class BannerAdWidget extends StatelessWidget {
  final bool showAd;

  const BannerAdWidget({super.key, required this.showAd});

  @override
  Widget build(BuildContext context) {
    if (!showAd) return const SizedBox.shrink();

    // Placeholder for google_mobile_ads BannerAd.
    // In production, this will be replaced with a real AdWidget
    // wrapping a BannerAd from the google_mobile_ads package.
    return Container(
      width: double.infinity,
      height: 50,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Text(
        '광고',
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      ),
    );
  }
}
