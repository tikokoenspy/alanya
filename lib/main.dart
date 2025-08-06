
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/user.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/auth_service.dart';
import 'services/chat_service.dart';
import 'services/theme_provider.dart';
import 'utils/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  runApp(const AlanyaApp());
}

class AlanyaApp extends StatelessWidget {
  const AlanyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ChatService()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          SystemChrome.setSystemUIOverlayStyle(
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: themeProvider.isDarkMode ? Brightness.light : Brightness.dark,
              statusBarBrightness: themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
            ),
          );

          return MaterialApp(
            title: 'Alanya',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: _buildThemeData(brightness: Brightness.light),
            darkTheme: _buildThemeData(brightness: Brightness.dark),
            home: const HomeScreen(),
            onGenerateRoute: (settings) {
              if (settings.name == '/chat') {
                final User user = settings.arguments as User;
                return MaterialPageRoute(builder: (context) => ChatScreen(user: user));
              }
              return null;
            },
          );
        },
      ),
    );
  }
  
  ThemeData _buildThemeData({required Brightness brightness}) {
    final bool isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryText = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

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
      textTheme: GoogleFonts.interTextTheme(ThemeData(brightness: brightness).textTheme).apply(
        bodyColor: primaryText,
        displayColor: primaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        iconTheme: IconThemeData(color: secondaryText),
        titleTextStyle: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: primaryText),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: secondaryText,
      ),
    );
  }
}