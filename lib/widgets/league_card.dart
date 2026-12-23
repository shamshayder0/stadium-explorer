import 'package:flutter/material.dart';
import '../models/league.dart';
import 'network_image.dart';

class LeagueCard extends StatelessWidget {
  final League league;
  final VoidCallback onTap;

  const LeagueCard({
    super.key,
    required this.league,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8EDE9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: NetworkImageBox(
                  imageUrl: league.badge,
                  width: 86,
                  height: 86,
                  radius: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              league.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFF1B2B23),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              league.country,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF77857D)),
            ),
          ],
        ),
      ),
    );
  }
}
