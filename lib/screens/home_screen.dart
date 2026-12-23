import 'package:flutter/material.dart';
import '../models/league.dart';
import '../services/sports_service.dart';
import '../widgets/league_card.dart';
import 'league_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SportsService sportsService = SportsService();
  final TextEditingController searchController = TextEditingController();

  List<League> leagues = [];
  bool isLoading = true;
  String? errorMessage;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    getLeagues();
  }

  Future<void> getLeagues() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await sportsService.getFootballLeagues();
      if (!mounted) return;
      setState(() {
        leagues = result;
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

  List<League> get filteredLeagues {
    if (searchText.trim().isEmpty) return leagues;
    return leagues.where((league) {
      return league.name.toLowerCase().contains(searchText.toLowerCase()) ||
          league.country.toLowerCase().contains(searchText.toLowerCase());
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Stadium Explorer',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.4),
        ),
        actions: [
          IconButton(
            onPressed: getLeagues,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: getLeagues,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF176B4D),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Discover the game's homes",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Explore football leagues, teams and their stadiums.',
                        style: TextStyle(
                          color: Color(0xFFD8EAE1),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search leagues or countries',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE6ECE8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE6ECE8)),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Football Leagues',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1B2B23),
                      ),
                    ),
                    const Spacer(),
                    if (!isLoading && errorMessage == null)
                      Text(
                        '${filteredLeagues.length} leagues',
                        style: const TextStyle(
                          color: Color(0xFF819087),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildLeagueContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeagueContent() {
    if (isLoading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return SizedBox(
        height: 280,
        child: _MessageState(
          icon: Icons.wifi_off_rounded,
          title: 'Could not load leagues',
          message: errorMessage!,
          buttonText: 'Try again',
          onPressed: getLeagues,
        ),
      );
    }

    if (filteredLeagues.isEmpty) {
      return const SizedBox(
        height: 240,
        child: _MessageState(
          icon: Icons.search_off_rounded,
          title: 'No leagues found',
          message: 'Try another league or country name.',
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredLeagues.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final league = filteredLeagues[index];
        return LeagueCard(
          league: league,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LeagueScreen(league: league),
              ),
            );
          },
        );
      },
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onPressed;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: const Color(0xFF8A9A90)),
            const SizedBox(height: 14),
            Text(title,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7B8981))),
            if (buttonText != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onPressed, child: Text(buttonText!)),
            ],
          ],
        ),
      ),
    );
  }
}
