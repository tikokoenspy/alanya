import 'package:flutter/material.dart'; // <--- CORRECTION : L'import manquant est ajouté.

/// Ce provider gère l'état du thème (clair ou sombre) de l'application.
/// Il notifie ses auditeurs lorsqu'un changement de thème est effectué.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark; // Thème par défaut

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Bascule le thème de l'application.
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // Informe les widgets d'une mise à jour
  }
}