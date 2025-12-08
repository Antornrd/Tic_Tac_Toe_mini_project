import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/leaderboard_service.dart';

class GameVsAiScreen extends StatefulWidget {
  const GameVsAiScreen({super.key});

  @override
  State<GameVsAiScreen> createState() => _GameVsAiScreenState();
}

class _GameVsAiScreenState extends State<GameVsAiScreen> {
  List<String> board = List.filled(9, "");
  static const winningPatterns = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  String currentPlayer = "X";
  int playerScore = 0;
  int aiScore = 0;
  int roundsPlayed = 0;
  String? statusMessage;
  String? matchWinner;

  bool isPlayerTurn = true;
  String aiDifficulty = "Easy"; // default

  @override
  Widget build(BuildContext context) {
    final username = context.watch<UserProvider>().username;

    return Scaffold(
      appBar: AppBar(
        title: Text("🤖 AI Mode — $username"),
        actions: [
          IconButton(onPressed: resetMatch, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          _difficultySelector(),

          const SizedBox(height: 10),
          Text("Round: $roundsPlayed / 5",
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 10),
          Text("Score — You: $playerScore | AI: $aiScore",
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 20),

          Expanded(child: IgnorePointer(
            ignoring: !isPlayerTurn,
            child: _buildBoard(),
          )),

          if (statusMessage != null) _statusPanel(),
        ],
      ),
    );
  }

  Widget _difficultySelector() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: DropdownButton<String>(
        value: aiDifficulty,
        icon: const Icon(Icons.arrow_drop_down),
        items: const [
          DropdownMenuItem(value: "Easy", child: Text("Easy AI")),
          DropdownMenuItem(value: "Medium", child: Text("Medium AI")),
          DropdownMenuItem(value: "Hard", child: Text("Hard AI")),
        ],
        onChanged: (value) {
          setState(() => aiDifficulty = value!);
        },
      ),
    );
  }

  Widget _buildBoard() {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 9,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
      itemBuilder: (_, index) => GestureDetector(
        onTap: () => _playMove(index),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isPlayerTurn
                ? Colors.blueGrey.shade200
                : Colors.blueGrey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              board[index],
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPanel() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Text(
            statusMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const SizedBox(height: 10),
          if (matchWinner == null)
            ElevatedButton(
              onPressed: resetRound,
              child: const Text("🔁 Next Round"),
            ),
          if (matchWinner != null)
            ElevatedButton(
              onPressed: resetMatch,
              child: const Text("🔥 Rematch"),
            ),
        ],
      ),
    );
  }

  // --- GAME LOGIC ---

  void _playMove(int index) {
    if (!isPlayerTurn || board[index] != "" || matchWinner != null) return;

    setState(() {
      board[index] = "X";
      isPlayerTurn = false;
    });

    if (_isGameOver()) return;

    Future.delayed(const Duration(milliseconds: 500), _makeAiMove);
  }

  void _makeAiMove() {
    if (matchWinner != null || statusMessage != null) return;

    int move = _bestMove();
    setState(() {
      board[move] = "O";
    });

    _isGameOver();

    if (statusMessage == null) {
      isPlayerTurn = true;
    }
  }

  bool _isGameOver() {
    if (statusMessage != null) return true;

    if (_checkWinner("X")) {
      playerScore += 3;
      roundsPlayed++;
      statusMessage = "🎉 You win the round!";
      _updateMatch();
      return true;
    }

    if (_checkWinner("O")) {
      aiScore += 3;
      roundsPlayed++;
      statusMessage = "🤖 AI wins the round!";
      _updateMatch();
      return true;
    }

    if (!board.contains("")) {
      playerScore++;
      aiScore++;
      roundsPlayed++;
      statusMessage = "🤝 Draw!";
      _updateMatch();
      return true;
    }

    return false;
  }

  void _updateMatch() {
    if (roundsPlayed >= 5) {
      matchWinner = playerScore > aiScore ? "Player" : "AI";
      final username = context.read<UserProvider>().username;

      LeaderboardService().saveAiMatch(
        playerWon: matchWinner == "Player",
        username: username,
      );

      statusMessage = "🏆 $matchWinner wins the match!";
    }
    setState(() {});
  }

  bool _checkWinner(String player) {
    for (var p in winningPatterns) {
      if (board[p[0]] == player &&
          board[p[1]] == player &&
          board[p[2]] == player) {
        return true;
      }
    }
    return false;
  }

  // --- AI LOGIC WITH DIFFICULTY ---

  int _bestMove() {
    switch (aiDifficulty) {
      case "Easy":
        return _randomMove();
      case "Medium":
        return _mediumMove();
      case "Hard":
        return _hardMove();
    }
    return _randomMove();
  }

  int _randomMove() {
    final empty = board.asMap()
        .entries
        .where((e) => e.value == "")
        .map((e) => e.key)
        .toList();
    empty.shuffle();
    return empty.first;
  }

  int _mediumMove() {
    // Try blocking first, otherwise random
    for (int i = 0; i < 9; i++) {
      if (board[i] == "") {
        List<String> test = List.from(board);
        test[i] = "X";
        if (_checkTestWinner(test, "X")) return i;
      }
    }
    return _randomMove();
  }

  int _hardMove() {
    // Try win
    for (int i = 0; i < 9; i++) {
      if (board[i] == "") {
        List<String> test = List.from(board);
        test[i] = "O";
        if (_checkTestWinner(test, "O")) return i;
      }
    }

    // Block
    for (int i = 0; i < 9; i++) {
      if (board[i] == "") {
        List<String> test = List.from(board);
        test[i] = "X";
        if (_checkTestWinner(test, "X")) return i;
      }
    }

    // center
    if (board[4] == "") return 4;

    // first empty
    return _randomMove();
  }

  bool _checkTestWinner(List<String> b, String player) {
    return winningPatterns.any(
      (p) => b[p[0]] == player && b[p[1]] == player && b[p[2]] == player,
    );
  }

  // --- RESET LOGIC ---

  void resetRound() {
    setState(() {
      board = List.filled(9, "");
      statusMessage = null;
      isPlayerTurn = true;
    });
  }

  void resetMatch() {
    setState(() {
      board = List.filled(9, "");
      playerScore = 0;
      aiScore = 0;
      roundsPlayed = 0;
      matchWinner = null;
      statusMessage = null;
      isPlayerTurn = true;
    });
  }
}
