import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  final _service = LeaderboardService();

  @override
  void initState() {
    super.initState();
    _future = _service.loadLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🏆 AI Leaderboard"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          // 1) En cours de chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Erreur -> on affiche l'erreur exacte pour debug
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Erreur de chargement :\n${snapshot.error}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            );
          }

          // 3) Pas de données
          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(
              child: Text(
                "No AI matches yet 😴",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          // 4) On a des scores -> on affiche
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (_, index) {
              final entry = data[index];

              final username = entry["username"] ?? "Unknown";
              final matches = entry["aiMatches"] ?? 0;
              final wins = entry["aiWins"] ?? 0;

              return ListTile(
                leading: CircleAvatar(
                  child: Text("#${index + 1}"),
                ),
                title: Text(username),
                subtitle: Text(
                  "Matches: $matches  •  Wins: $wins",
                ),
                trailing: Text(
                  "$wins",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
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
