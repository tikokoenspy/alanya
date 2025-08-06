
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/theme_provider.dart';
import '../../widgets/user_avatar.dart';
import '../../utils/colors.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final User? currentUser = authService.currentUser;
    final themeProvider = context.watch<ThemeProvider>();

    if (currentUser == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text("Connexion de l'utilisateur..."),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.read<AuthService>().signIn("demo@user.com", "password"),
              child: const Text("Simuler la connexion"),
            )
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      children: [
        _ProfileHeader(user: currentUser),
        const SizedBox(height: 32),
        _buildSectionCard(context: context, children: [
          // On utilise maintenant 'menuTitle'
          _ProfileMenuItem(icon: Icons.online_prediction, menuTitle: 'Statut', subtitle: 'Disponible', onTap: () {}),
          _ProfileMenuItem(icon: Icons.star_border, menuTitle: 'Premium', onTap: () {}, trailing: const Chip(label: Text('PRO'), backgroundColor: AppColors.primary, labelStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold), padding: EdgeInsets.zero)),
        ]),
        const SizedBox(height: 24),
        _buildSectionCard(context: context, children: [
          _ProfileMenuItem(
            icon: Icons.dark_mode_outlined,
            menuTitle: 'Mode sombre',
            onTap: () => themeProvider.toggleTheme(!themeProvider.isDarkMode),
            trailing: Switch(value: themeProvider.isDarkMode, onChanged: (value) => themeProvider.toggleTheme(value), activeColor: AppColors.primary),
          ),
          _ProfileMenuItem(icon: Icons.notifications_outlined, menuTitle: 'Notifications', onTap: () {}),
          _ProfileMenuItem(icon: Icons.security_outlined, menuTitle: 'Confidentialité', onTap: () {}),
        ]),
         const SizedBox(height: 24),
         _buildSectionCard(context: context, children: [
           _ProfileMenuItem(icon: Icons.help_outline, menuTitle: 'Aide et Support', onTap: () {}),
           _ProfileMenuItem(icon: Icons.logout, menuTitle: 'Déconnexion', color: AppColors.error, onTap: () => context.read<AuthService>().signOut(), hasArrow: false),
         ]),
      ],
    );
  }

  Widget _buildSectionCard({required BuildContext context, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final User user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        UserAvatar(imageUrl: user.profileImage, name: user.name, radius: 50, showBorder: true),
        const SizedBox(height: 16),
        Text(user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(user.email, style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color)),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  // --- CORRECTION ---
  // 1. La propriété est renommée pour éviter les conflits.
  final String menuTitle;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? color;
  final bool hasArrow;

  const _ProfileMenuItem({
    required this.icon,
    // 2. Le constructeur est mis à jour.
    required this.menuTitle,
    required this.onTap,
    this.subtitle,
    this.trailing,
    // 3. La faute de frappe est corrigée ici.
    this.color,
    this.hasArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = color ?? Theme.of(context).colorScheme.onSurface;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: titleColor),
      // 4. On utilise la nouvelle propriété pour le texte du titre.
      title: Text(menuTitle, style: TextStyle(color: titleColor, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing ?? (hasArrow ? const Icon(Icons.chevron_right) : null),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}