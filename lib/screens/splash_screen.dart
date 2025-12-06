import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class SplashScreen extends StatefulWidget {
const SplashScreen({super.key});

@override
State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

@override
void initState() {
super.initState();
_loadUser();
}

Future<void> _loadUser() async {
/// Small splash delay
await Future.delayed(const Duration(seconds: 1));


final user = FirebaseAuth.instance.currentUser;

if (!mounted) return;

/// 🔹 If user NOT logged in → go login
if (user == null) {
  Navigator.pushReplacementNamed(context, "/login");
  return;
}

/// Default username
String username = user.email ?? "Player";

try {
  /// 🔥 Try fetching username in Firestore
  final doc = await FirebaseFirestore.instance
      .collection("users")
      .doc(user.uid)
      .get();

  if (doc.exists && doc.data()?["username"] != null) {
    username = doc.data()!["username"];
  }
} catch (_) {
  /// Fail silently, keep email as fallback
}

/// 🔥 Store inside Provider
if (mounted) {
  Provider.of<UserProvider>(context, listen: false).setUsername(username);
}

/// 🚀 Navigate to menu
if (mounted) {
  Navigator.pushReplacementNamed(context, "/menu");
}


}

@override
Widget build(BuildContext context) {
return Scaffold(
body: Container(
decoration: const BoxDecoration(
gradient: LinearGradient(
colors: [Colors.blue, Colors.lightBlueAccent],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
),
child: Center(
child: Image.asset("assets/images/logo.png", width: 150),
),
),
);
}
}
