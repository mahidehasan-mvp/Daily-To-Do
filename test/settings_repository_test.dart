import 'package:flutter_test/flutter_test.dart';
import 'package:daily_to_do/features/settings/data/settings_repository.dart';
import 'package:daily_to_do/features/settings/domain/settings.dart';

void main() {
  group('SettingsRepository', () {
    test('getSettings returns default settings', () async {
      final repository = SettingsRepositoryImpl();
      final settings = await repository.getSettings();
      expect(settings, const Settings(isDarkMode: false, language: 'en'));
    });
  });
}
