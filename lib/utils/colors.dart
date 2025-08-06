//---> PATH: lib/utils/colors.dart
// [REMPLACEZ L'INTÉGRALITÉ DE CE FICHIER]

import 'package:flutter/material.dart';

/// Palette de couleurs professionnelle inspirée des maquettes de l'application.
///
/// Cette classe centralise toutes les couleurs pour assurer une cohérence visuelle
/// et faciliter la maintenance des thèmes clair et sombre.
class AppColors {
  // --- Couleurs de Marque et Accents ---
  // Utilisées de manière cohérente dans les deux thèmes.
  static const Color primary = Color(0xFF2972FF); // Un bleu vif et moderne.
  static const Color primaryLight = Color(0xFF6B9EFF);
  static const Color accent = Color(0xFF00E676); // Vert pour les indicateurs "en ligne", notifications.

  // --- Thème Sombre ---
  static const Color darkBackground = Color(0xFF0D1117); // Fond très sombre, style GitHub.
  static const Color darkSurface = Color(0xFF161B22);   // Pour les cartes, AppBars, BottomNavBars.
  static const Color darkTextPrimary = Color(0xFFC9D1D9);   // Texte principal, bien lisible.
  static const Color darkTextSecondary = Color(0xFF8B949E); // Texte secondaire, moins proéminent.

  // --- Thème Clair ---
  static const Color lightBackground = Color(0xFFF0F2F5); // Fond neutre et doux, style messageries modernes.
  static const Color lightSurface = Colors.white;         // Cartes et barres blanches et épurées.
  static const Color lightTextPrimary = Color(0xFF050505);   // Texte noir pour un contraste élevé.
  static const Color lightTextSecondary = Color(0xFF65676B); // Texte gris pour les informations secondaires.

  // --- Couleurs Sémantiques ---
  // Pour les retours visuels (erreurs, succès).
  static const Color error = Color(0xFFF44336);
  static const Color success = Color(0xFF4CAF50);
  static const Color info = Color(0xFF2196F3);

  // --- Statuts Utilisateur ---
  static const Color online = Color(0xFF4CAF50);
  static const Color away = Color(0xFFFFC107);
  static const Color busy = Color(0xFFF44336);
}