import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/postmortem_item.dart';
import '../models/user_profile.dart';

class StorageService {
  static const String _accountsKey = 'karirquest_accounts_v1';
  static const String _sessionKey = 'karirquest_session_email_v1';
  static const String _profileKey = 'levelup_karier_profile_v2';
  static const String _missionsPrefix = 'levelup_karier_missions_v6_';
  static const String _postmortemsKey = 'levelup_karier_postmortems_v1';

  Future<List<UserProfile>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => UserProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAccounts(List<UserProfile> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  Future<bool> emailExists(String email) async {
    final normalized = email.trim().toLowerCase();
    final accounts = await _loadAccounts();
    return accounts.any((a) => a.email.trim().toLowerCase() == normalized);
  }

  Future<bool> registerAccount(UserProfile profile) async {
    final normalized = profile.email.trim().toLowerCase();
    final accounts = await _loadAccounts();
    if (normalized.isNotEmpty &&
        accounts.any((a) => a.email.trim().toLowerCase() == normalized)) {
      return false;
    }

    final cleanProfile = profile.copyWith(email: normalized);
    accounts.add(cleanProfile);
    await _saveAccounts(accounts);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, normalized);
    await prefs.setString(_profileKey, jsonEncode(cleanProfile.toJson()));
    return true;
  }

  Future<UserProfile?> loginAccount(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    final accounts = await _loadAccounts();
    for (final acc in accounts) {
      if (acc.email.trim().toLowerCase() == normalized &&
          acc.password == password) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_sessionKey, normalized);
        await prefs.setString(_profileKey, jsonEncode(acc.toJson()));
        return acc;
      }
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_profileKey);
  }

  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionEmail = prefs.getString(_sessionKey);
    if (sessionEmail != null && sessionEmail.isNotEmpty) {
      final accounts = await _loadAccounts();
      for (final acc in accounts) {
        if (acc.email.trim().toLowerCase() ==
            sessionEmail.trim().toLowerCase()) {
          return acc;
        }
      }
    }

    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = profile.email.trim().toLowerCase();
    final cleanProfile = profile.copyWith(email: normalized);

    final accounts = await _loadAccounts();
    final idx = accounts.indexWhere(
      (a) => a.email.trim().toLowerCase() == normalized && normalized.isNotEmpty,
    );
    if (idx != -1) {
      accounts[idx] = cleanProfile;
      await _saveAccounts(accounts);
    } else if (normalized.isNotEmpty) {
      accounts.add(cleanProfile);
      await _saveAccounts(accounts);
    }

    await prefs.setString(_sessionKey, normalized);
    await prefs.setString(_profileKey, jsonEncode(cleanProfile.toJson()));
  }

  Future<List<Mission>> loadMissions({
    CareerProfession profession = CareerProfession.webDev,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_missionsPrefix${profession.id}';
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      final initial = InitialData.getMissionsForProfession(profession);
      await saveMissions(initial, profession: profession);
      return initial;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .map((item) => Mission.fromJson(item as Map<String, dynamic>))
          .toList();
      final schemaKey = 'missions_schema_v3_${profession.id}';
      final schemaDone = prefs.getBool(schemaKey) ?? false;
      final isLegacyGameDev = profession == CareerProfession.gameDev &&
          (!schemaDone ||
              list.any((m) =>
                  m.title.contains('CIA Triad') || m.id.startsWith('cy_')));
      final isLegacyMobileDev = profession == CareerProfession.mobileDev &&
          (!schemaDone || list.any((m) => m.id.startsWith('qa_')));
      if (isLegacyGameDev || isLegacyMobileDev) {
        final initial = InitialData.getMissionsForProfession(profession);
        await saveMissions(initial, profession: profession);
        await prefs.setBool(schemaKey, true);
        return initial;
      }
      return list;
    } catch (_) {
      final initial = InitialData.getMissionsForProfession(profession);
      await saveMissions(initial, profession: profession);
      return initial;
    }
  }

  Future<void> saveMissions(
    List<Mission> missions, {
    CareerProfession profession = CareerProfession.webDev,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_missionsPrefix${profession.id}';
    final encoded = jsonEncode(missions.map((m) => m.toJson()).toList());
    await prefs.setString(key, encoded);
  }

  Future<List<Mission>> resetMissions({
    CareerProfession profession = CareerProfession.webDev,
  }) async {
    final initial = InitialData.getMissionsForProfession(profession);
    await saveMissions(initial, profession: profession);
    return initial;
  }

  Future<List<PostmortemItem>> loadPostmortems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_postmortemsKey);
    if (raw == null || raw.isEmpty) {
      final initial = InitialData.getInitialPostmortems();
      await savePostmortems(initial);
      return initial;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => PostmortemItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      final initial = InitialData.getInitialPostmortems();
      await savePostmortems(initial);
      return initial;
    }
  }

  Future<void> savePostmortems(List<PostmortemItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((p) => p.toJson()).toList());
    await prefs.setString(_postmortemsKey, encoded);
  }

  static const String _dailyLoginDayKey = 'daily_login_day';
  static const String _dailyLoginLastDateKey = 'daily_login_last_date';

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<({int currentDay, bool canClaimToday})> loadDailyLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDay = prefs.getInt(_dailyLoginDayKey) ?? 0;
    final lastDate = prefs.getString(_dailyLoginLastDateKey);
    final today = _todayKey();

    if (lastDate == today) {
      return (currentDay: savedDay.clamp(1, 7), canClaimToday: false);
    }

    final nextDay = savedDay >= 7 ? 1 : savedDay + 1;
    return (currentDay: nextDay, canClaimToday: true);
  }

  static const String _energyResetDateKey = 'energy_reset_last_date';

  /// Automatically refills energy to maxEnergy every new calendar day (00:00).
  Future<UserProfile> resetEnergyIfNewDay(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final lastReset = prefs.getString(_energyResetDateKey);
    if (lastReset == today) return profile;

    await prefs.setString(_energyResetDateKey, today);
    if (profile.energy >= UserProfile.maxEnergy) return profile;

    final updated = profile.copyWith(energy: UserProfile.maxEnergy);
    await saveProfile(updated);
    return updated;
  }

  Future<void> claimDailyLoginReward(int day) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyLoginDayKey, day.clamp(1, 7));
    await prefs.setString(_dailyLoginLastDateKey, _todayKey());
  }
}
