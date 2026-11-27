import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small device-local settings (not synced to the server).
abstract interface class SettingsStore {
  String? get localeCode;
  Future<void> setLocaleCode(String? code);
}

/// Default; used in tests. main() overrides it with [SharedPrefsSettingsStore].
class MemorySettingsStore implements SettingsStore {
  @override
  String? localeCode;

  @override
  Future<void> setLocaleCode(String? code) async => localeCode = code;
}

class SharedPrefsSettingsStore implements SettingsStore {
  SharedPrefsSettingsStore(this._prefs);

  final SharedPreferences _prefs;
  static const _localeKey = 'locale';

  @override
  String? get localeCode => _prefs.getString(_localeKey);

  @override
  Future<void> setLocaleCode(String? code) async =>
      code == null ? await _prefs.remove(_localeKey) : await _prefs.setString(_localeKey, code);
}

final settingsStoreProvider = Provider<SettingsStore>((_) => MemorySettingsStore());

/// FR-23. `null` = follow the device language.
final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(settingsStoreProvider).localeCode;
    return code == null ? null : Locale(code);
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    await ref.read(settingsStoreProvider).setLocaleCode(locale?.languageCode);
  }
}
