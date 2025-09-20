// lib/main.dart
import 'package:alanaya/core/api/api_client.dart';
import 'package:alanaya/services/socket_service.dart';
import 'package:alanaya/utils/colors.dart';
import 'package:alanaya/blocs/auth/auth_bloc.dart';
import 'package:alanaya/repositories/auth_repository.dart';
import 'package:alanaya/screens/home/home_screen.dart';
import 'package:alanaya/screens/welcome/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:google_fonts/google_fonts.dart';

// Fichiers de routage et modèles de données nécessaires
import 'package:alanaya/router.dart';
import 'package:alanaya/models/chat_item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  runApp(const AlanyaApp());
}

class AlanyaApp extends StatelessWidget {
  const AlanyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // On fournit les singletons (services, repositories) à toute l'application
    // via MultiRepositoryProvider. C'est la base de l'injection de dépendances.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiClient>(create: (_) => ApiClient()),
        RepositoryProvider<SocketService>(create: (_) => SocketService()),
        RepositoryProvider<AuthRepository>(
          create: (context) =>
              AuthRepository(apiClient: context.read<ApiClient>()),
        ),
      ],
      // Le Bloc d'authentification est global, car son état est nécessaire partout.
      child: BlocProvider<AuthBloc>(
        create: (context) => AuthBloc(
          authRepository: context.read<AuthRepository>(),
        )..add(AuthAppStarted()), // On vérifie l'état au démarrage.
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alanya',
      debugShowCheckedModeBanner: false,
      theme: _buildThemeData(brightness: Brightness.light),
      darkTheme: _buildThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.dark, // Thème sombre par défaut
      onGenerateRoute:
          AppRouter.onGenerateRoute, // Utilisation du routeur centralisé
      home: BlocConsumer<AuthBloc, AuthState>(
        // 'listener' réagit aux changements d'état sans reconstruire l'UI.
        // Idéal pour des actions comme la navigation, les snackbars, ou ici, la connexion socket.
        listener: (context, state) {
          if (state.status == AuthStatusValue.authenticated) {
            context.read<SocketService>().connect(state.user!);
          } else if (state.status == AuthStatusValue.unauthenticated) {
            context.read<SocketService>().disconnect();
          }
        },
        // 'builder' reconstruit l'UI en fonction de l'état.
        builder: (context, state) {
          switch (state.status) {
            case AuthStatusValue.authenticated:
              return const HomeScreen();
            case AuthStatusValue.unauthenticated:
              return const WelcomeScreen();
            case AuthStatusValue.unknown:
              return const Scaffold(
                backgroundColor: AppColors.darkBackground,
                body: Center(child: CircularProgressIndicator()),
              );
          }
        },
      ),
    );
  }

  // Méthode pour construire le thème de l'application
  ThemeData _buildThemeData({required Brightness brightness}) {
    final bool isDark = brightness == Brightness.dark;
    final background =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return ThemeData(
      brightness: brightness,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        onSecondary: Colors.black,
        error: AppColors.error,
        onError: Colors.white,
        background: background,
        onBackground: primaryText,
        surface: surface,
        onSurface: primaryText,
      ),
      textTheme: GoogleFonts.interTextTheme(
              ThemeData(brightness: brightness).textTheme)
          .apply(
        bodyColor: primaryText,
        displayColor: primaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        iconTheme: IconThemeData(color: secondaryText),
        titleTextStyle: GoogleFonts.inter(
            fontSize: 20, fontWeight: FontWeight.w600, color: primaryText),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: secondaryText,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),
    );
  }
}
