import 'package:flutter/material.dart';
import '../models/team.dart';
import 'network_image.dart';

class TeamCard extends StatelessWidget {
  final Team team;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const TeamCard({
    super.key,
    required this.team,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8EDE9)),
        ),
        child: Row(
          children: [
            StadiumPhoto(
              imageUrl: team.stadiumImage,
              stadiumName: team.stadium,
              country: team.country,
              width: 84,
              height: 84,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    team.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B2B23),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    team.stadium ?? 'Stadium information unavailable',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF748279),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Color(0xFF176B4D)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          team.stadiumLocation ?? team.country,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF89958E)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onFavorite,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.redAccent : const Color(0xFF809087),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
