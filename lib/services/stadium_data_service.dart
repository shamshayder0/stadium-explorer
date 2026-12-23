import 'dart:convert';
import 'package:http/http.dart' as http;

/// Looks up extra stadium facts in Wikidata when TheSportsDB has no capacity.
class StadiumData {
  final String? capacity;
  final String? imageUrl;
  final String? location;
  final String? description;

  const StadiumData({this.capacity, this.imageUrl, this.location, this.description});
}

class StadiumDataService {
  static final Map<String, Future<StadiumData?>> _cache = {};

  Future<StadiumData?> getStadiumData(String stadiumName, String country) {
    final name = stadiumName.trim();
    if (name.isEmpty) return Future.value(null);
    final key = '$name|$country'.toLowerCase();
    return _cache.putIfAbsent(key, () => _lookup(name, country));
  }

  Future<StadiumData?> _lookup(String name, String country) async {
    try {
      final searchUri = Uri.https('www.wikidata.org', '/w/api.php', {
        'action': 'wbsearchentities',
        'search': name,
        'language': 'en',
        'uselang': 'en',
        'format': 'json',
        'limit': '10',
        'origin': '*',
      });
      final searchResponse = await http.get(searchUri).timeout(const Duration(seconds: 20));
      if (searchResponse.statusCode != 200) return null;

      final searchJson = jsonDecode(searchResponse.body) as Map<String, dynamic>;
      final results = (searchJson['search'] as List?) ?? [];
      if (results.isEmpty) return null;

      // Score all likely stadium matches, then inspect several candidates.
      // The previous implementation selected one search result and stopped;
      // if that entity had no P1083 capacity claim, no fallback was attempted.
      final normalizedName = _normalize(name);
      final normalizedCountry = _normalize(country);
      final candidates = <Map<String, dynamic>>[];
      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final label = _normalize((item['label'] ?? '').toString());
        final description = _normalize((item['description'] ?? '').toString());
        final aliases = (item['aliases'] as List? ?? [])
            .map((alias) => _normalize((alias is Map ? alias['value'] : alias).toString()))
            .toList();

        var score = 0;
        if (label == normalizedName || aliases.contains(normalizedName)) score += 12;
        if (label.contains(normalizedName) || normalizedName.contains(label)) score += 7;
        if (aliases.any((alias) => alias.contains(normalizedName) || normalizedName.contains(alias))) score += 5;
        if (description.contains('stadium') || description.contains('arena') || description.contains('football ground')) score += 5;
        if (normalizedCountry.isNotEmpty && description.contains(normalizedCountry)) score += 2;
        if (score >= 7) {
          item['_stadiumScore'] = score;
          candidates.add(item);
        }
      }
      candidates.sort((a, b) => (b['_stadiumScore'] as int).compareTo(a['_stadiumScore'] as int));

      StadiumData? fallbackData;
      for (final candidate in candidates.take(8)) {
        final id = (candidate['id'] ?? '').toString();
        if (id.isEmpty) continue;
        final entityUri = Uri.https('www.wikidata.org', '/wiki/Special:EntityData/$id.json');
        final entityResponse = await http.get(entityUri).timeout(const Duration(seconds: 20));
        if (entityResponse.statusCode != 200) continue;

        final entityJson = jsonDecode(entityResponse.body) as Map<String, dynamic>;
        final entity = (entityJson['entities'] as Map?)?[id] as Map<String, dynamic>?;
        if (entity == null) continue;
        final claims = (entity['claims'] as Map<String, dynamic>?) ?? {};

        final capacity = _readCapacity(claims['P1083']);
        final imageUrl = _readImage(claims['P18']);
        final descriptions = entity['descriptions'] as Map?;
        final descriptionText = descriptions?['en']?['value']?.toString();
        final sitelinks = entity['sitelinks'] as Map?;
        final articleTitle = (sitelinks?['enwiki']?['title'] ?? '').toString();

        // Capacity is the priority. Keep looking through other candidates
        // when this entity only provides an image or a description.
        if (capacity != null) {
          return StadiumData(
            capacity: capacity,
            imageUrl: imageUrl,
            location: articleTitle.isEmpty ? null : articleTitle,
            description: descriptionText,
          );
        }
        if (fallbackData == null &&
            (imageUrl != null || (descriptionText != null && descriptionText.isNotEmpty))) {
          fallbackData = StadiumData(
            imageUrl: imageUrl,
            location: articleTitle.isEmpty ? null : articleTitle,
            description: descriptionText,
          );
        }
      }
      if (fallbackData != null) return fallbackData;
    } catch (_) {
      // A lookup failure must not stop the rest of the app.
    }
    return null;
  }

  String? _readCapacity(dynamic rawClaims) {
    if (rawClaims is! List) return null;
    // Prefer preferred-rank statements, then normal-rank statements.
    final statements = rawClaims.whereType<Map>().toList()
      ..sort((a, b) {
        final ar = a['rank'] == 'preferred' ? 0 : (a['rank'] == 'deprecated' ? 2 : 1);
        final br = b['rank'] == 'preferred' ? 0 : (b['rank'] == 'deprecated' ? 2 : 1);
        return ar.compareTo(br);
      });

    for (final statement in statements) {
      if (statement['rank'] == 'deprecated') continue;
      final mainsnak = statement['mainsnak'] as Map?;
      final dataValue = mainsnak?['datavalue'] as Map?;
      final value = dataValue?['value'];
      final amount = value is Map ? value['amount']?.toString() : null;
      if (amount == null) continue;
      final parsed = double.tryParse(amount.replaceAll('+', '').trim());
      if (parsed == null || parsed <= 0) continue;
      return parsed.round().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
    }
    return null;
  }

  String? _readImage(dynamic rawClaims) {
    if (rawClaims is! List) return null;
    for (final statement in rawClaims.whereType<Map>()) {
      final mainsnak = statement['mainsnak'] as Map?;
      final fileName = mainsnak?['datavalue']?['value']?.toString();
      if (fileName != null && fileName.trim().isNotEmpty) {
        return 'https://commons.wikimedia.org/wiki/Special:FilePath/${Uri.encodeComponent(fileName)}?width=1200';
      }
    }
    return null;
  }

  String _normalize(String value) => value.toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
