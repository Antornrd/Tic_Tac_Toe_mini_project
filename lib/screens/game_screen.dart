import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<String> board = List.filled(9, "");
  String currentPlayer = "X";
  int scoreX = 0;
  int scoreO = 0;
  int roundsPlayed = 0;
  String? statusMessage;
  String? matchWinner;

  static const winningPatterns = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  void handleTap(int index) {
    if (board[index] != "" || matchWinner != null) return;

    setState(() {
      board[index] = currentPlayer;

      if (checkWinner()) {
        _handleWin();
      } else if (!board.contains("")) {
        _handleDraw();
      } else {
        currentPlayer = currentPlayer == "X" ? "O" : "X";
      }
    });
  }

  bool checkWinner() {
    for (var p in winningPatterns) {
      if (board[p[0]] == currentPlayer &&
          board[p[1]] == currentPlayer &&
          board[p[2]] == currentPlayer) {
        return true;
      }
    }
    return false;
  }

  void _handleWin() {
    if (currentPlayer == "X") {
      scoreX += 3;
    } else {
      scoreO += 3;
    }
    roundsPlayed++;
    statusMessage = "🎉 Round won by $currentPlayer!";
    _endRoundLogic();
  }

  void _handleDraw() {
    scoreX += 1;
    scoreO += 1;
    roundsPlayed++;
    statusMessage = "🤝 Draw!";
    _endRoundLogic();
  }

  void _endRoundLogic() {
    if (roundsPlayed >= 5) {
      matchWinner = scoreX > scoreO ? "X" : "O";
      statusMessage = "🏆 Player $matchWinner wins the match!";
    }
  }

  void resetRound() {
    setState(() {
      board = List.filled(9, "");
      currentPlayer = currentPlayer == "X" ? "O" : "X";
      statusMessage = null;
    });
  }

  void resetMatch() {
    setState(() {
      scoreX = 0;
      scoreO = 0;
      roundsPlayed = 0;
      matchWinner = null;
      resetRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final username = context.watch<UserProvider>().username;

    return Scaffold(
      appBar: AppBar(
        title: Text("Tic Tac Toe — $username"),
        actions: [
          IconButton(onPressed: resetMatch, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text("Turn: $currentPlayer", style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          Text("Round: $roundsPlayed / 5", style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Text("Score — X: $scoreX  |  O: $scoreO",
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 20),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
              itemCount: 9,
              itemBuilder: (_, index) => GestureDetector(
                onTap: () => handleTap(index),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      board[index],
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          if (statusMessage != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    statusMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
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
            ),
        ],
      ),
    );
  }
}
