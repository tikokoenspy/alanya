import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales (bleu comme demandé)
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color primaryDark = Color(0xFF0D47A1);
  
  // Couleurs d'interface sombre
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color cardBackground = Color(0xFF2C2C2C);
  static const Color inputBackground = Color(0xFF373737);
  
  // Couleurs de texte
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textHint = Color(0xFF757575);
  
  // Couleurs d'état en ligne
  static const Color online = Color(0xFF4CAF50);
  static const Color offline = Color(0xFF757575);
  static const Color away = Color(0xFFFF9800);
  static const Color busy = Color(0xFFF44336);
  static const Color doNotDisturb = Color(0xFF9C27B0);
  
  // Couleurs des messages
  static const Color sentMessage = Color(0xFF1976D2);
  static const Color receivedMessage = Color(0xFF424242);
  static const Color messageTime = Color(0xFF9E9E9E);
  
  // Couleurs d'accent
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);
  
  // Couleurs pour les appels vidéo
  static const Color videoCallBackground = Color(0xFF000000);
  static const Color videoCallSurface = Color(0xFF1A1A1A);
  static const Color videoCallAccent = Color(0xFF00BCD4);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Couleurs avec opacité
  static Color get primaryWithOpacity => primary.withOpacity(0.1);
  static Color get surfaceWithOpacity => surface.withOpacity(0.8);
  static Color get cardWithOpacity => cardBackground.withOpacity(0.9);
  
  // Méthodes utilitaires
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'online':
      case 'available':
        return online;
      case 'busy':
        return busy;
      case 'away':
        return away;
      case 'dnd':
      case 'donotdisturb':
        return doNotDisturb;
      default:
        return offline;
    }
  }
  
  static Color getMessageStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'sent':
        return textSecondary;
      case 'delivered':
        return textSecondary;
      case 'read':
        return primary;
      case 'failed':
        return error;
      default:
        return textSecondary;
    }
  }
}