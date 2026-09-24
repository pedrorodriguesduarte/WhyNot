import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:why_not/shared/models/models.dart';

class LocalCache {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _store async => _prefs ??= await SharedPreferences.getInstance();

  Future<void> saveUser(UserModel user) async {
    final prefs = await _store;
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  Future<UserModel?> readUser() async {
    final raw = (await _store).getString('user');
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveMission(MissionModel mission) async {
    final prefs = await _store;
    await prefs.setString('mission', jsonEncode(mission.toJson()));
  }

  Future<MissionModel?> readMission() async {
    final raw = (await _store).getString('mission');
    if (raw == null) return null;
    return MissionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveHistory(List<HistoryItem> items) async {
    final prefs = await _store;
    await prefs.setString('history', jsonEncode(items.map((item) => item.toJson()).toList()));
  }

  Future<List<HistoryItem>> readHistory() async {
    final raw = (await _store).getString('history');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((item) => HistoryItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> clear() async {
    final prefs = await _store;
    await prefs.remove('user');
    await prefs.remove('mission');
    await prefs.remove('history');
  }
}
