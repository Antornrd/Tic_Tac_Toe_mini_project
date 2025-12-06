import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String _username = "Player";

  String get username => _username;

  /// Set username from login/register/splash
  void setUsername(String value) {
    _username = value;
    notifyListeners();
  }

  /// Reset after logout
  void clear() {
    _username = "Player";
    notifyListeners();
  }
}
