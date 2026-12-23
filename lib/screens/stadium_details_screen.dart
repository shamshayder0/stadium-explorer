import 'package:flutter/material.dart';
import '../models/team.dart';
import '../services/favorites_service.dart';
import '../services/stadium_description_service.dart';
import '../services/stadium_data_service.dart';
import '../widgets/network_image.dart';

class StadiumDetailsScreen extends StatefulWidget {
  final Team team;
  final String league;

  const StadiumDetailsScreen({
    super.key,
    required this.team,
    required this.league,
  });

  @override
  State<StadiumDetailsScreen> createState() => _StadiumDetailsScreenState();
}

class _StadiumDetailsScreenState extends State<StadiumDetailsScreen> {
  final FavoritesService favoritesService = FavoritesService();
  final StadiumDescriptionService descriptionService = StadiumDescriptionService();
  final StadiumDataService stadiumDataService = StadiumDataService();
  Future<StadiumData?>? stadiumDataFuture;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    checkFavorite();
    final stadiumName = widget.team.stadium ?? '';
    if (widget.team.capacity == null || widget.team.stadiumImage == null) {
      stadiumDataFuture = stadiumDataService.getStadiumData(stadiumName, widget.team.country);
    }
  }

  Future<void> checkFavorite() async {
    final favorites = await favoritesService.getFavorites();
    if (!mounted) return;
    setState(() {
      isFavorite = favorites.any((team) => team.id == widget.team.id);
    });
  }

  Future<void> toggleFavorite() async {
    await favoritesService.toggleFavorite(widget.team);
    await checkFavorite();
  }

  @override
  Widget build(BuildContext context) {
    final team = widget.team;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stadium Details',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.redAccent : null),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          StadiumPhoto(
            imageUrl: team.stadiumImage,
            stadiumName: team.stadium,
            country: team.country,
            width: double.infinity,
            height: 220,
            radius: 22,
            showCredit: true,
          ),
          const SizedBox(height: 18),
          Text(
            team.stadium ?? 'Stadium information unavailable',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1B2B23),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            team.name,
            style: const TextStyle(
                fontSize: 14, color: Color(0xFF176B4D), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FutureBuilder<StadiumData?>(
                  future: stadiumDataFuture,
                  builder: (context, snapshot) {
                    final capacity = team.capacity ?? snapshot.data?.capacity;
                    return _InfoTile(
                      icon: Icons.people_alt_outlined,
                      label: 'Capacity',
                      value: capacity != null
                          ? '$capacity seats'
                          : snapshot.connectionState == ConnectionState.waiting
                              ? 'Checking available sources...'
                              : 'Not listed in available sources',
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: team.stadiumLocation ?? team.country,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.emoji_events_outlined,
            label: 'League',
            value: widget.league,
          ),
          const SizedBox(height: 18),
          const Text(
            'About the Stadium',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          FutureBuilder<StadiumDescription?>(
            future: team.description != null && team.description!.trim().isNotEmpty
                ? Future.value(null)
                : descriptionService.getDescription(
                    team.stadium ?? '', team.country),
            builder: (context, snapshot) {
              final apiDescription = team.description?.trim();
              if (apiDescription != null && apiDescription.isNotEmpty) {
                return Text(
                  apiDescription,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Color(0xFF66756C),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Loading stadium description...'),
                    ],
                  ),
                );
              }

              final result = snapshot.data;
              if (result == null) {
                return const Text(
                  'A description for this stadium could not be found.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Color(0xFF66756C),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.text,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFF66756C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Source: Wikipedia',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF176B4D), size: 20),
          const SizedBox(height: 9),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF849188))),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF24342B))),
        ],
      ),
    );
  }
}
