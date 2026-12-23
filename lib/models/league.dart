class League {
  final String id;
  final String name;
  final String country;
  final String? badge;
  final String? sport;

  League({
    required this.id,
    required this.name,
    required this.country,
    this.badge,
    this.sport,
  });

  factory League.fromJson(Map<String, dynamic> json) {
    final id = (json['idLeague'] ?? '').toString();
    final name = (json['strLeague'] ?? 'Unknown League').toString();
    final country = (json['strCountry'] ?? 'International').toString();
    final remoteBadge = _validImage(json['strBadge']) ?? _validImage(json['strLogo']);
    return League(
      id: id,
      name: name,
      country: country,
      badge: remoteBadge ?? demoAssetForLeague(id: id, name: name, country: country),
      sport: json['strSport']?.toString(),
    );
  }

  static String demoAssetForLeague({
    required String id,
    required String name,
    required String country,
  }) {
    final n = name.toLowerCase();
    final c = country.toLowerCase();
    if (id == '4328' || n.contains('premier league') || c == 'england') {
      return 'assets/leagues/epl.png';
    }
    if (n.contains('la liga') || n.contains('laliga') || c == 'spain') {
      return 'assets/leagues/laliga.png';
    }
    if (n.contains('bundesliga') || c == 'germany') {
      return 'assets/leagues/bundesliga.png';
    }
    if (n.contains('serie a') && c == 'italy') {
      return 'assets/leagues/serie_a.png';
    }
    if (n.contains('ligue 1') || c == 'france') {
      return 'assets/leagues/ligue_1.png';
    }
    if (n.contains('brasileir') || c == 'brazil') {
      return 'assets/leagues/brasileirao.png';
    }
    if (n.contains('saudi') || c == 'saudi arabia') {
      return 'assets/leagues/saudi_pro.png';
    }
    if (n.contains('iraq') || c == 'iraq') {
      return 'assets/leagues/iraq_stars.png';
    }
    return 'assets/leagues/default_league.png';
  }

  static String? _validImage(dynamic value) {
    if (value == null ||
        value.toString().trim().isEmpty ||
        value.toString().toLowerCase() == 'null') {
      return null;
    }
    return value.toString().trim();
  }
}
