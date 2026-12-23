import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/team.dart';

class FavoritesService {
  static const String _key = 'favorite_teams';

  Future<List<Team>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    return saved.map((item) {
      final Map<String, dynamic> json = jsonDecode(item);
      return Team.fromJson(json);
    }).toList();
  }

  Future<void> toggleFavorite(Team team) async {
    final prefs = await SharedPreferences.getInstance();
    final teams = await getFavorites();
    final exists = teams.any((item) => item.id == team.id);

    if (exists) {
      teams.removeWhere((item) => item.id == team.id);
    } else {
      teams.add(team);
    }

    await prefs.setStringList(
      _key,
      teams.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
