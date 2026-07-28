import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/settings_repository.dart';
import '../../domain/models/settings_model.dart';

class SettingsNotifier extends StateNotifier<AsyncValue<AgencySettings>> {
  final SettingsRepository _repository;
  
  SettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final settings = await _repository.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateSettings(AgencySettings newSettings) async {
    try {
      await _repository.updateSettings(newSettings);
      state = AsyncValue.data(newSettings);
    } catch (e) {
      // Keep old state but log error or set error state
    }
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => SettingsRepository());

final settingsProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<AgencySettings>>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
