import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/league.dart';
import '../models/team.dart';

class SportsService {
  // TheSportsDB public free API key.
  static const String _apiKey = '123';
  static const String _baseUrl = 'https://www.thesportsdb.com/api/v1/json/$_apiKey';

  // Request selected countries, then keep only their main top divisions.
  static const List<String> _footballCountries = [
    'England',
    'Spain',
    'Germany',
    'Italy',
    'France',
    'Brazil',
    'Saudi Arabia',
    'Iraq',
  ];

  Future<List<League>> getFootballLeagues() async {
    final results = await Future.wait(
      _footballCountries.map((country) => _getLeaguesByCountry(country)),
    );

    final Map<String, League> uniqueLeagues = {};
    for (final countryLeagues in results) {
      for (final league in countryLeagues) {
        if (league.id.isNotEmpty) {
          uniqueLeagues[league.id] = league;
        }
      }
    }

    // Ensure the English Premier League is present even if the country search
    // response omits it. The stable TheSportsDB league ID is 4328.
    if (!uniqueLeagues.containsKey('4328')) {
      final premierLeague = await _getLeagueById('4328');
      if (premierLeague != null) {
        uniqueLeagues[premierLeague.id] = premierLeague;
      }
    }
    // A final safety net for the English Premier League if the free API
    // temporarily omits its league record. Its official ID is 4328.
    uniqueLeagues.putIfAbsent('4328', () => League(
      id: '4328',
      name: 'English Premier League',
      country: 'England',
      badge: 'assets/leagues/epl.png',
      sport: 'Soccer',
    ));

    final leagues = uniqueLeagues.values
        .where(_isTopDivision)
        .toList();
    leagues.sort((a, b) {
      final countryCompare = a.country.compareTo(b.country);
      return countryCompare != 0 ? countryCompare : a.name.compareTo(b.name);
    });
    return leagues;
  }



  Future<League?> _getLeagueById(String id) async {
    try {
      final url = Uri.parse('$_baseUrl/lookupleague.php?id=$id');
      final response = await http.get(url).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      final Map<String, dynamic> data = jsonDecode(response.body);
      final rows = data['leagues'] as List<dynamic>? ?? [];
      if (rows.isEmpty || rows.first is! Map<String, dynamic>) return null;
      return League.fromJson(rows.first as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  bool _isTopDivision(League league) {
    final name = league.name.toLowerCase();
    final country = league.country.toLowerCase();

    // Keep the main first-division competitions only.
    final topLeagueNames = [
      'premier league',
      'la liga',
      'laliga',
      'bundesliga',
      'serie a',
      'ligue 1',
      'brasileirao serie a',
      'brasileirão série a',
      'saudi pro league',
      'roshn saudi league',
      'iraqi stars league',
      'iraqi premier league',
    ];

    if (topLeagueNames.any((keyword) => name.contains(keyword))) {
      // Avoid including second-tier competitions that happen to contain
      // the words "Premier League" in their name.
      if (name.contains('2') || name.contains('second') || name.contains('women')) {
        return false;
      }
      return true;
    }

    // Some API records use country-specific names without a standard title.
    if (country == 'brazil' && name.contains('serie a')) return true;
    if (country == 'iraq' &&
        (name.contains('stars league') || name.contains('premier league'))) {
      return true;
    }
    return false;
  }

  Future<List<League>> _getLeaguesByCountry(String country) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/search_all_leagues.php?c=${Uri.encodeQueryComponent(country)}&s=Soccer',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) return [];

      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> rows = data['countries'] ?? data['leagues'] ?? [];

      return rows
          .whereType<Map<String, dynamic>>()
          .where((item) =>
              (item['strSport'] ?? '').toString().toLowerCase() == 'soccer')
          .map((item) => League.fromJson(item))
          .toList();
    } catch (_) {
      // A missing country or a temporary API issue should not block other countries.
      return [];
    }
  }

  Future<List<Team>> getTeamsByLeague(String leagueName) async {
    final encodedLeague = Uri.encodeQueryComponent(leagueName);
    final url = Uri.parse('$_baseUrl/search_all_teams.php?l=$encodedLeague');
    final response = await http.get(url).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Could not load teams (${response.statusCode}).');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> rows = data['teams'] ?? [];

    final teams = rows
        .whereType<Map<String, dynamic>>()
        .map((item) => Team.fromJson(item))
        .toList();

    // search_all_teams can omit some stadium fields. Enrich each team with
    // lookupteam.php so stadium photo, location, capacity and description
    // are read from the detailed team record when available.
    final enrichedTeams = await Future.wait(teams.map(_enrichTeamDetails));
    enrichedTeams.sort((a, b) => a.name.compareTo(b.name));
    return enrichedTeams;
  }

  Future<Team> _enrichTeamDetails(Team team) async {
    if (team.id.isEmpty) return team;
    try {
      final uri = Uri.parse('$_baseUrl/lookupteam.php?id=${Uri.encodeQueryComponent(team.id)}');
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return team;
      final Map<String, dynamic> data = jsonDecode(response.body);
      final rows = data['teams'] as List<dynamic>? ?? [];
      if (rows.isEmpty || rows.first is! Map<String, dynamic>) return team;
      final detailed = Team.fromJson(rows.first as Map<String, dynamic>);
      return Team(
        id: team.id,
        name: team.name,
        country: detailed.country.isNotEmpty ? detailed.country : team.country,
        badge: detailed.badge ?? team.badge,
        stadium: detailed.stadium ?? team.stadium,
        stadiumImage: detailed.stadiumImage ?? team.stadiumImage,
        stadiumLocation: detailed.stadiumLocation ?? team.stadiumLocation,
        capacity: detailed.capacity ?? team.capacity,
        surface: detailed.surface ?? team.surface,
        description: detailed.description ?? team.description,
        league: detailed.league ?? team.league,
      );
    } catch (_) {
      // Keep the original team data if the detail endpoint is unavailable.
      return team;
    }
  }
}
