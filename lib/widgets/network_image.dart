import 'package:flutter/material.dart';
import '../services/stadium_image_service.dart';

class NetworkImageBox extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  const NetworkImageBox({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.radius = 14,
  });

  bool _isAsset(String url) => url.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFEAF0EC),
        alignment: Alignment.center,
        child: url == null || url.isEmpty
            ? const Icon(Icons.stadium_rounded, color: Color(0xFF7B9387), size: 34)
            : _isAsset(url)
                ? Image.asset(
                    url,
                    width: width,
                    height: height,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.stadium_rounded,
                          color: Color(0xFF7B9387), size: 34);
                    },
                  )
                : Image.network(
                    url,
                    width: width,
                    height: height,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/leagues/default_league.png',
                        width: width,
                        height: height,
                        fit: fit,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.stadium_rounded,
                          color: Color(0xFF7B9387),
                          size: 34,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class StadiumPhoto extends StatelessWidget {
  final String? imageUrl;
  final String? stadiumName;
  final String country;
  final double? width;
  final double? height;
  final double radius;
  final bool showCredit;

  const StadiumPhoto({
    super.key,
    required this.imageUrl,
    required this.stadiumName,
    required this.country,
    this.width,
    this.height,
    this.radius = 14,
    this.showCredit = false,
  });

  Widget _demoOrCommonsFallback() {
    final name = stadiumName?.trim() ?? '';
    final demoAsset = StadiumImageService.demoAssetForStadium(name);
    return FutureBuilder<StadiumImage?>(
      future: StadiumImageService().findImage(name, country),
      builder: (context, snapshot) {
        final result = snapshot.data;
        final displayUrl = result?.url ?? demoAsset;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            NetworkImageBox(
              imageUrl: displayUrl,
              width: width,
              height: height,
              fit: BoxFit.cover,
              radius: radius,
            ),
            if (showCredit && result != null) ...[
              const SizedBox(height: 5),
              Text(
                'Photo: ${result.credit} • ${result.license}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Color(0xFF7B8981)),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return _demoOrCommonsFallback();

    if (url.startsWith('assets/')) {
      return NetworkImageBox(
        imageUrl: url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        radius: radius,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                width: width,
                height: height,
                color: const Color(0xFFEAF0EC),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
        errorBuilder: (context, error, stackTrace) => _demoOrCommonsFallback(),
      ),
    );
  }
}
