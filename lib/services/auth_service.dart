import 'package:flutter/foundation.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  // Connexion utilisateur
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      // Simulation d'un appel API
      await Future.delayed(const Duration(seconds: 2));

      // Validation simple pour la démo
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email et mot de passe requis');
      }

      if (password.length < 6) {
        throw Exception('Le mot de passe doit contenir au moins 6 caractères');
      }

      // Création d'un utilisateur fictif
      _currentUser = User(
        id: 'auth_user_${DateTime.now().millisecondsSinceEpoch}',
        name: _getNameFromEmail(email),
        email: email,
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
        about: 'Utilise WhatsApp Meet',
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Inscription utilisateur
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      // Simulation d'un appel API
      await Future.delayed(const Duration(seconds: 2));

      // Validations
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        throw Exception('Tous les champs sont requis');
      }

      if (password.length < 6) {
        throw Exception('Le mot de passe doit contenir au moins 6 caractères');
      }

      if (!_isValidEmail(email)) {
        throw Exception('Format d\'email invalide');
      }

      // Création du nouvel utilisateur
      _currentUser = User(
        id: 'new_user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
        about: 'Nouveau sur WhatsApp Meet',
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Connexion avec Google (simulation)
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _error = null;

    try {
      await Future.delayed(const Duration(seconds: 1));

      _currentUser = User(
        id: 'google_user_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Utilisateur Google',
        email: 'user@gmail.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
        about: 'Connecté via Google',
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    _setLoading(true);

    try {
      // Simulation d'un appel API pour déconnexion
      await Future.delayed(const Duration(milliseconds: 500));

      _currentUser = null;
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _setLoading(false);
  }

  // Mise à jour du profil utilisateur
  Future<bool> updateProfile({
    String? name,
    String? about,
    String? profileImage,
    UserStatus? status,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _error = null;

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        about: about ?? _currentUser!.about,
        profileImage: profileImage ?? _currentUser!.profileImage,
        status: status ?? _currentUser!.status,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Mise à jour du statut en ligne
  void updateOnlineStatus(bool isOnline) {
    if (_currentUser == null) return;

    _currentUser = _currentUser!.copyWith(
      isOnline: isOnline,
      lastSeen: DateTime.now(),
    );

    notifyListeners();
  }

  // Réinitialisation du mot de passe
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _error = null;

    try {
      if (!_isValidEmail(email)) {
        throw Exception('Format d\'email invalide');
      }

      // Simulation d'un appel API
      await Future.delayed(const Duration(seconds: 1));

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Vérification de l'authentification automatique
  Future<void> checkAuthStatus() async {
    _setLoading(true);

    try {
      // Simulation de vérification du token stocké
      await Future.delayed(const Duration(seconds: 1));

      // Pour la démo, on peut garder l'utilisateur connecté
      // En production, vérifier le token JWT stocké
      
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  // Méthodes utilitaires privées
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  String _getNameFromEmail(String email) {
    final username = email.split('@')[0];
    return username.split('.').map((part) => 
        part[0].toUpperCase() + part.substring(1)
    ).join(' ');
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Nettoyage des erreurs
  void clearError() {
    _error = null;
    notifyListeners();
  }
}