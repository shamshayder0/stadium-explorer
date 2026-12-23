class Team {
  final String id;
  final String name;
  final String country;
  final String? badge;
  final String? stadium;
  final String? stadiumImage;
  final String? stadiumLocation;
  final String? capacity;
  final String? surface;
  final String? description;
  final String? league;

  Team({
    required this.id,
    required this.name,
    required this.country,
    this.badge,
    this.stadium,
    this.stadiumImage,
    this.stadiumLocation,
    this.capacity,
    this.surface,
    this.description,
    this.league,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: (json['idTeam'] ?? '').toString(),
      name: (json['strTeam'] ?? 'Unknown Team').toString(),
      country: (json['strCountry'] ?? '').toString(),
      badge: _clean(json['strTeamBadge']),
      stadium: _clean(json['strStadium']),
      stadiumImage: _clean(json['strStadiumThumb']),
      stadiumLocation: _clean(json['strStadiumLocation']),
      capacity: _cleanCapacity(json['intStadiumCapacity']),
      surface: _clean(json['strStadiumSurface']),
      description: _clean(json['strStadiumDescription']),
      league: _clean(json['strLeague']),
    );
  }

  static String? _cleanCapacity(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim().replaceAll(',', '');
    final number = int.tryParse(text);
    if (number == null || number <= 0) return null;
    return number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  static String? _clean(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  bool get hasStadium => stadium != null && stadium!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'idTeam': id,
      'strTeam': name,
      'strCountry': country,
      'strTeamBadge': badge,
      'strStadium': stadium,
      'strStadiumThumb': stadiumImage,
      'strStadiumLocation': stadiumLocation,
      'intStadiumCapacity': capacity,
      'strStadiumSurface': surface,
      'strStadiumDescription': description,
      'strLeague': league,
    };
  }
}
