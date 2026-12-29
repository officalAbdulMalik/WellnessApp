import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'backend.dart';
import 'models.dart';

/// Keeps the guest profile on the device.
class LocalStore implements ProfileStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _profile = 'profile';
  static const _checkIns = 'checkins';
  static const _onboarded = 'onboarded';

  bool get onboarded => _prefs.getBool(_onboarded) ?? false;

  Future<void> setOnboarded() => _prefs.setBool(_onboarded, true);

  @override
  Future<Profile?> load(String? uid) async {
    final raw = _prefs.getString(_profile);
    if (raw == null) return null;
    try {
      return Profile.fromMap((jsonDecode(raw) as Map).cast<String, Object?>());
    } on Object {
      return null;
    }
  }

  @override
  Future<void> save(String? uid, Profile profile) => _prefs.setString(_profile, jsonEncode(profile.toMap()));

  @override
  Future<void> addCheckIn(String? uid, CheckIn checkIn) async {
    final list = _prefs.getStringList(_checkIns) ?? <String>[];
    list.add(jsonEncode(checkIn.toMap()));
    // Keep the last 200 so the list cannot grow without limit.
    await _prefs.setStringList(_checkIns, list.length > 200 ? list.sublist(list.length - 200) : list);
  }

  @override
  Future<void> delete(String? uid) async {
    await _prefs.remove(_profile);
    await _prefs.remove(_checkIns);
  }
}
