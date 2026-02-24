import 'package:jlpt_app/repositories/settings_repository.dart';

class PurchaseService {
  static const String removeAdsProductId = 'remove_ads';

  final SettingsRepository settingsRepository;

  PurchaseService({required this.settingsRepository});

  Future<bool> isAdRemoved() async {
    return settingsRepository.getBool('ad_removed', defaultValue: false);
  }

  Future<void> saveAdRemovalState(bool removed) async {
    await settingsRepository.setBool('ad_removed', removed);
  }

  Future<int> getCompletedSessionCount() async {
    return settingsRepository.getInt('completed_sessions', defaultValue: 0);
  }

  Future<void> incrementSessionCount() async {
    final current = await getCompletedSessionCount();
    await settingsRepository.setInt('completed_sessions', current + 1);
  }
}
