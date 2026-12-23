import 'dart:convert';
import 'package:http/http.dart' as http;

class StadiumDescription {
  final String text;
  final String sourceUrl;

  const StadiumDescription({required this.text, required this.sourceUrl});
}

class StadiumDescriptionService {
  static final Map<String, Future<StadiumDescription?>> _cache = {};

  Future<StadiumDescription?> getDescription(
    String stadiumName,
    String country,
  ) {
    final name = stadiumName.trim();
    if (name.isEmpty) return Future.value(null);

    final key = '$name|$country'.toLowerCase();
    return _cache.putIfAbsent(key, () => _searchWikipedia(name, country));
  }

  Future<StadiumDescription?> _searchWikipedia(
    String stadiumName,
    String country,
  ) async {
    try {
      // Search Wikipedia for an article about this stadium.
      final searchUri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': '"$stadiumName" stadium $country',
        'srnamespace': '0',
        'srlimit': '5',
        'format': 'json',
        'origin': '*',
      });

      final searchResponse = await http
          .get(searchUri, headers: {'Api-User-Agent': 'StadiumExplorer/1.0'})
          .timeout(const Duration(seconds: 15));
      if (searchResponse.statusCode != 200) return null;

      final Map<String, dynamic> searchData = jsonDecode(searchResponse.body);
      final List<dynamic> results = searchData['query']?['search'] ?? [];
      if (results.isEmpty) return null;

      // Try the best search result first, then the remaining close matches.
      for (final result in results) {
        if (result is! Map<String, dynamic>) continue;
        final title = (result['title'] ?? '').toString();
        if (title.isEmpty) continue;

        final summaryUri = Uri.https(
          'en.wikipedia.org',
          '/api/rest_v1/page/summary/${title.replaceAll(' ', '_')}',
        );
        final summaryResponse = await http
            .get(summaryUri, headers: {'Api-User-Agent': 'StadiumExplorer/1.0'})
            .timeout(const Duration(seconds: 15));
        if (summaryResponse.statusCode != 200) continue;

        final Map<String, dynamic> summary = jsonDecode(summaryResponse.body);
        final extract = (summary['extract'] ?? '').toString().trim();
        final pageUrl = (summary['content_urls']?['desktop']?['page'] ?? '')
            .toString();

        if (extract.isEmpty || summary['type'] == 'disambiguation') continue;
        if (pageUrl.isEmpty) continue;

        return StadiumDescription(text: extract, sourceUrl: pageUrl);
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
