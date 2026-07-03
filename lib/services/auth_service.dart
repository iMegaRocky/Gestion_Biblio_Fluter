import 'package:flutter/material.dart';
import '../models/user_model.dart';

/// Service gérant la session utilisateur (Connexion, Inscription et Déconnexion)
class AuthService extends ChangeNotifier {
  // Singleton Pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Utilisateurs fictifs enregistrés localement en mémoire RAM
  final Map<String, String> _credentials = {
    'etudiant@test.com': '123456',
    'gerant@test.com': '123456',
  };

  final Map<String, UserModel> _profiles = {
    'etudiant@test.com': UserModel(name: 'Marie Curie', email: 'etudiant@test.com', role: 'étudiant'),
    'gerant@test.com': UserModel(name: 'Prof. René Descartes', email: 'gerant@test.com', role: 'gérant'),
  };

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  /// Tente de connecter l'utilisateur avec ses informations d'accès
  bool login(String email, String password, String expectedRole) {
    if (_credentials.containsKey(email) && _credentials[email] == password) {
      final profile = _profiles[email];
      if (profile != null && profile.role.toLowerCase() == expectedRole.toLowerCase()) {
        _currentUser = profile;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  /// Crée localement un nouvel utilisateur simulé
  bool register(String name, String email, String password, String role) {
    if (_credentials.containsKey(email)) {
      return false; // L'email existe déjà
    }
    _credentials[email] = password;
    final newUser = UserModel(name: name, email: email, role: role);
    _profiles[email] = newUser;
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  /// Déconnecte l'utilisateur courant de sa session active
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  /// Permet de modifier le nom de l'utilisateur courant depuis son profil
  void updateProfileName(String newName) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: newName);
      _profiles[_currentUser!.email] = _currentUser!;
      notifyListeners();
    }
  }
}