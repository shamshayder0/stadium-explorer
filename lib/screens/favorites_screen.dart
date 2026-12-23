import 'package:flutter/material.dart';
import '../models/team.dart';
import '../services/favorites_service.dart';
import '../widgets/team_card.dart';
import 'stadium_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService favoritesService = FavoritesService();

  List<Team> favoriteTeams = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }


  Future<void> loadFavorites() async {
    try {
      final loaded = await favoritesService.getFavorites();
      if (!mounted) return;
      setState(() {
        favoriteTeams = loaded;
        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> removeFavorite(Team team) async {
    await favoritesService.toggleFavorite(team);
    await loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Stadiums',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: loadFavorites,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_off, size: 42),
                        const SizedBox(height: 10),
                        Text(errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                            onPressed: loadFavorites,
                            child: const Text('Try again')),
                      ],
                    ),
                  ),
                )
              : favoriteTeams.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border,
                                size: 52, color: Color(0xFF91A097)),
                            SizedBox(height: 12),
                            Text('No favorites yet',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17)),
                            SizedBox(height: 6),
                            Text(
                              'Save a team stadium and it will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF7B8981)),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: favoriteTeams.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final team = favoriteTeams[index];
                        return TeamCard(
                          team: team,
                          isFavorite: true,
                          onFavorite: () => removeFavorite(team),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StadiumDetailsScreen(
                                  team: team,
                                  league: team.league ?? 'Football',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
    );
  }
}
