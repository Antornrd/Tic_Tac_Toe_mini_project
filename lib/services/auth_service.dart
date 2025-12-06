import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
final FirebaseAuth _auth = FirebaseAuth.instance;

/// 🔹 Inscription
Future<User?> register(String email, String password) async {
try {
UserCredential result = await _auth.createUserWithEmailAndPassword(
email: email,
password: password,
);
return result.user;
} catch (e) {
print("Register error: $e");
return null;
}
}

/// 🔹 Connexion
Future<User?> login(String email, String password) async {
try {
UserCredential result = await _auth.signInWithEmailAndPassword(
email: email,
password: password,
);
return result.user;
} catch (e) {
print("Login error: $e");
return null;
}
}

/// 🔹 Déconnexion
Future<void> logout() async {
try {
await _auth.signOut();
} catch (e) {
print("Logout error: $e");
}
}

/// 🔹 Utilisateur courant
User? get currentUser => _auth.currentUser;
}
