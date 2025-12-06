import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tic_tac_toe_firebase/services/auth_service.dart';
import 'package:tic_tac_toe_firebase/screens/login_screen.dart';
import '../providers/user_provider.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔹 Lire username depuis Provider
    final username = Provider.of<UserProvider>(context).username ?? "Player";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),
      extendBodyBehindAppBar: true,

      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade300,
            ],
          ),
        ),

        child: Center(   // <-- centrer tout verticalement
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset("assets/images/logo.png", width: 120),

              const SizedBox(height: 30),

              // 🔥 Username centré, formaté
              Text(
                "Hello, $username 👋",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 60),

              _menuButton(context, "👥 Play Multiplayer", "/game_2p", Colors.green),
              _menuButton(context, "🤖 Play vs AI", "/game_ai", Colors.indigo),
              _menuButton(context, "🏆 Leaderboard", "/leaderboard", Colors.orange),
              _menuButton(context, "⚙️ Settings", "/settings", Colors.grey.shade800),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔥 Central button template
  Widget _menuButton(
      BuildContext context, String label, String route, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(label),
      ),
    );
  }
}
