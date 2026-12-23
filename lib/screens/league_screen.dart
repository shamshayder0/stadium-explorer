import 'package:flutter/material.dart';
import '../models/league.dart';
import '../models/team.dart';
import '../services/sports_service.dart';
import '../services/favorites_service.dart';
import '../widgets/team_card.dart';
import 'stadium_details_screen.dart';

class LeagueScreen extends StatefulWidget {
  final League league;

  const LeagueScreen({super.key, required this.league});

  @override
  State<LeagueScreen> createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<LeagueScreen>
    with SingleTickerProviderStateMixin {
  final SportsService sportsService = SportsService();
  final FavoritesService favoritesService = FavoritesService();
  late TabController tabController;

  List<Team> teams = [];
  Set<String> favoriteIds = {};
  bool isLoading = true;
  String? errorMessage;

  List<Team> get stadiumTeams =>
      teams.where((team) => team.hasStadium).toList();

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    getTeams();
    getFavorites();
  }

  Future<void> getTeams() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await sportsService.getTeamsByLeague(widget.league.name);
      if (!mounted) return;
      setState(() {
        teams = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = error.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  Future<void> getFavorites() async {
    final result = await favoritesService.getFavorites();
    if (!mounted) return;
    setState(() {
      favoriteIds = result.map((team) => team.id).toSet();
    });
  }

  Future<void> toggleFavorite(Team team) async {
    await favoritesService.toggleFavorite(team);
    await getFavorites();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.league.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                if (widget.league.badge != null)
                  Image.network(
                    widget.league.badge!,
                    width: 58,
                    height: 58,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.emoji_events, size: 42),
                  )
                else
                  const Icon(Icons.emoji_events, size: 42,
                      color: Color(0xFF176B4D)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.league.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(widget.league.country,
                          style: const TextStyle(
                              color: Color(0xFF7B8981), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isLoading && errorMessage == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _CountChip(label: 'Teams', count: teams.length),
                  const SizedBox(width: 8),
                  _CountChip(label: 'Stadiums', count: stadiumTeams.length),
                ],
              ),
            ),
          const SizedBox(height: 12),
          TabBar(
            controller: tabController,
            labelColor: const Color(0xFF176B4D),
            unselectedLabelColor: const Color(0xFF829087),
            indicatorColor: const Color(0xFF176B4D),
            tabs: const [
              Tab(text: 'Teams'),
              Tab(text: 'Stadiums'),
            ],
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 44, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Could not load teams',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: getTeams, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    return TabBarView(
      controller: tabController,
      children: [
        _teamList(teams, emptyMessage: 'No teams found for this league.'),
        _teamList(stadiumTeams,
            emptyMessage: 'No stadium information is available for these teams.'),
      ],
    );
  }

  Widget _teamList(List<Team> list, {required String emptyMessage}) {
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF7B8981))),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final team = list[index];
        return TeamCard(
          team: team,
          isFavorite: favoriteIds.contains(team.id),
          onFavorite: () => toggleFavorite(team),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StadiumDetailsScreen(
                  team: team,
                  league: widget.league.name,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final int count;

  const _CountChip({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2ED),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text('$label: $count',
          style: const TextStyle(
              color: Color(0xFF176B4D),
              fontWeight: FontWeight.w700,
              fontSize: 12)),
    );
  }
}
