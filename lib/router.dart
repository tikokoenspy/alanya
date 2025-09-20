// lib/router.dart
import 'package:flutter/material.dart';

// Importez tous les écrans que vous souhaitez rendre accessibles via la navigation.
import 'package:alanaya/screens/home/home_screen.dart';
import 'package:alanaya/screens/welcome/welcome_screen.dart';
import 'package:alanaya/screens/login/enter_phone_screen.dart';
import 'package:alanaya/screens/login/verify_otp_screen.dart';
import 'package:alanaya/screens/chat/chat_screen.dart';

// Importez les modèles de données nécessaires pour passer des arguments.
import 'package:alanaya/models/chat_item.dart';

/// La classe AppRouter centralise toute la logique de navigation de l'application.
/// Elle définit des constantes pour les noms de route afin d'éviter les erreurs de frappe
/// et fournit une méthode unique pour générer les routes.
class AppRouter {
  // --- Constantes pour les noms de route ---
  // Utiliser des constantes permet d'éviter les erreurs de frappe et facilite la recherche
  // de toutes les utilisations d'une route spécifique dans le code.
  static const String home = '/';
  static const String welcome = '/welcome';
  static const String enterPhone = '/enter-phone';
  static const String verifyOtp = '/verify-otp';
  static const String chat = '/chat';

  /// La méthode statique onGenerateRoute est le cœur du routeur.
  /// Elle est appelée par le MaterialApp chaque fois qu'une nouvelle route est demandée.
  /// Elle prend un objet RouteSettings qui contient le nom de la route (`settings.name`)
  /// et les arguments passés (`settings.arguments`).
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());

      case enterPhone:
        return MaterialPageRoute(builder: (_) => const EnterPhoneScreen());

      case verifyOtp:
        // Pour les routes avec arguments, il est crucial de vérifier et de caster
        // les arguments pour s'assurer qu'ils sont du bon type.
        if (settings.arguments is String) {
          final phoneNumber = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => VerifyOtpScreen(phoneNumber: phoneNumber),
          );
        }
        // Si les arguments ne sont pas du bon type, on retourne une page d'erreur.
        return _errorRoute('Arguments invalides pour la route /verify-otp');

      case chat:
        // Même principe pour l'écran de chat, qui attend un objet ChatItem.
        if (settings.arguments is ChatItem) {
          final chatItem = settings.arguments as ChatItem;
          return MaterialPageRoute(
            builder: (_) => ChatScreen(chatItem: chatItem),
          );
        }
        return _errorRoute('Arguments invalides pour la route /chat');

      default:
        // Si la route demandée n'est définie dans aucun des cas ci-dessus,
        // on retourne une page d'erreur standard.
        return _errorRoute('Route non trouvée: ${settings.name}');
    }
  }

  /// Une méthode privée pour générer une page d'erreur standardisée.
  /// Cela évite la duplication de code et assure une gestion cohérente des erreurs de navigation.
  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Erreur de Navigation'),
          ),
          body: Center(
            child: Text(message),
          ),
        );
      },
    );
  }
}
