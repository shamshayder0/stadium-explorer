import 'dart:convert';
import 'package:http/http.dart' as http;

class StadiumImage {
  final String url;
  final String credit;
  final String license;
  final bool isAsset;

  const StadiumImage({
    required this.url,
    required this.credit,
    required this.license,
    this.isAsset = false,
  });
}

class StadiumImageService {
  static final Map<String, Future<StadiumImage?>> _cache = {};

  // Local demo stadium images bundled in assets/stadiums/
  static const Map<String, String> _demoAssets = {
    'camp nou': 'assets/stadiums/camp_nou.png',
    'spotify camp nou': 'assets/stadiums/camp_nou.png',
    'santiago bernabeu': 'assets/stadiums/bernabeu.png',
    'santiago bernabéu': 'assets/stadiums/bernabeu.png',
    'san mames': 'assets/stadiums/san_mames.png',
    'san mamés': 'assets/stadiums/san_mames.png',
    'anfield': 'assets/stadiums/anfield.png',
    'emirates stadium': 'assets/stadiums/emirates.png',
    'etihad stadium': 'assets/stadiums/etihad.png',
    'stamford bridge': 'assets/stadiums/stamford_bridge.png',
    'old trafford': 'assets/stadiums/old_trafford.png',
    'tottenham hotspur stadium': 'assets/stadiums/tottenham.png',
  };

  static String demoAssetForStadium(String stadiumName) {
    final normalized = stadiumName
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _demoAssets[normalized] ?? 'assets/stadiums/default_stadium.png';
  }

  Future<StadiumImage?> findImage(String stadiumName, String country) {
    final name = stadiumName.trim();
    if (name.isEmpty) {
      return Future.value(
        const StadiumImage(
          url: 'assets/stadiums/default_stadium.png',
          credit: 'Local Demo Asset',
          license: 'Demo',
          isAsset: true,
        ),
      );
    }

    final key = '$name|$country'.toLowerCase();
    return _cache.putIfAbsent(key, () async {
      final normalized = name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      final knownAsset = _demoAssets[normalized];
      if (knownAsset != null) {
        return StadiumImage(
          url: knownAsset,
          credit: 'Local Demo Asset',
          license: 'Bundled Demo',
          isAsset: true,
        );
      }

      final remote = await _searchCommons(name, country);
      if (remote != null) return remote;

      return const StadiumImage(
        url: 'assets/stadiums/default_stadium.png',
        credit: 'Local Demo Asset',
        license: 'Bundled Demo',
        isAsset: true,
      );
    });
  }

  Future<StadiumImage?> _searchCommons(String stadiumName, String country) async {
    try {
      final searchText = '$stadiumName stadium $country';
      final uri = Uri.https('commons.wikimedia.org', '/w/api.php', {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': searchText,
        'gsrnamespace': '6',
        'gsrlimit': '6',
        'prop': 'imageinfo',
        'iiprop': 'url|extmetadata',
        'iiurlwidth': '1000',
        'format': 'json',
        'origin': '*',
      });

      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;

      final Map<String, dynamic> data = jsonDecode(response.body);
      final Map<String, dynamic> pages =
          (data['query']?['pages'] as Map<String, dynamic>?) ?? {};

      for (final page in pages.values) {
        if (page is! Map<String, dynamic>) continue;
        final title = (page['title'] ?? '').toString().toLowerCase().replaceAll('_', ' ');
        final normalizedName = stadiumName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final normalizedTitle = title
            .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final meaningfulTokens =
            normalizedName.split(' ').where((t) => t.length > 3).toList();
        final matchingTokens =
            meaningfulTokens.where((t) => normalizedTitle.contains(t)).length;
        if (!(normalizedTitle.contains(normalizedName) ||
            normalizedName.contains(normalizedTitle) ||
            (meaningfulTokens.isNotEmpty && matchingTokens >= meaningfulTokens.length))) {
          continue;
        }

        final imageInfo = page['imageinfo'];
        if (imageInfo is! List || imageInfo.isEmpty) continue;
        final info = imageInfo.first as Map<String, dynamic>;
        final imageUrl = (info['thumburl'] ?? info['url'] ?? '').toString();
        if (imageUrl.isEmpty) continue;

        final metadata = (info['extmetadata'] as Map<String, dynamic>?) ?? {};
        final artist = _plainText(metadata['Artist']?['value']);
        final license = _plainText(metadata['LicenseShortName']?['value']);

        return StadiumImage(
          url: imageUrl,
          credit: artist.isEmpty ? 'Wikimedia Commons' : artist,
          license: license.isEmpty ? 'See image page' : license,
          isAsset: false,
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  String _plainText(dynamic value) {
    if (value == null) return '';
    return value.toString().replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
