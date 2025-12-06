import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardService {
  final CollectionReference<Map<String, dynamic>> _scoresRef =
      FirebaseFirestore.instance.collection('ai_leaderboard');

  /// Charge tout le leaderboard IA UNE FOIS
  Future<List<Map<String, dynamic>>> loadLeaderboard() async {
    final query = await _scoresRef
        .orderBy('aiWins', descending: true)
        .orderBy('aiMatches', descending: true)
        .get();

    // Logs pour voir ce que Firestore renvoie
    print("🔥 Firestore a renvoyé ${query.docs.length} documents");
    for (final d in query.docs) {
      print("🔥 DOC = ${d.data()}");
    }

    return query.docs.map((e) => e.data()).toList();
  }

  /// Appelé à la fin d'un match IA
  Future<void> saveAiMatch({
    required bool playerWon,
    required String username,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = _scoresRef.doc(user.uid);
    final existing = await docRef.get();

    int winsBefore = 0;
    int matchesBefore = 0;

    if (existing.exists) {
      winsBefore = existing.data()?['aiWins'] ?? 0;
      matchesBefore = existing.data()?['aiMatches'] ?? 0;
    }

    await docRef.set(
      {
        'userId': user.uid,
        'username': username,
        'aiWins': playerWon ? winsBefore + 1 : winsBefore,
        'aiMatches': matchesBefore + 1,
        'lastUpdated': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
