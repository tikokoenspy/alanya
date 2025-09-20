// lib/screens/home/profile_tab.dart
import 'package:alanaya/blocs/auth/auth_bloc.dart';
import 'package:alanaya/models/user.dart';
import 'package:alanaya/screens/profile/edit_profile_screen.dart';
import 'package:alanaya/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      // BlocBuilder écoute les changements de AuthState et reconstruit l'UI.
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state.status == AuthStatusValue.authenticated) {
            final user = state.user!;
            return _ProfileView(user: user);
          }
          // Normalement, cet état n'est pas atteignable si l'utilisateur est sur HomeScreen,
          // mais c'est une bonne pratique de gérer tous les cas.
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final User user;
  const _ProfileView({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 24),
        // Section d'en-tête avec avatar et nom
        Column(
          children: [
            UserAvatar(
                name: user.name, imageUrl: user.profileImage, radius: 50),
            const SizedBox(height: 16),
            Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(user.about ?? 'Salut, j\'utilise Alanya !',
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
        const SizedBox(height: 24),
        const Divider(),
        // Section des actions et paramètres
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Modifier le profil'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Navigue vers l'écran d'édition en passant l'objet utilisateur actuel.
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Notifications et sons'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Confidentialité'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: const Text('Aide'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        const Divider(),
        ListTile(
          leading:
              Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
          title: Text(
            'Déconnexion',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          onTap: () {
            // Déclenche l'événement de déconnexion dans le AuthBloc.
            // L'UI réagira automatiquement au changement d'état pour afficher l'écran de bienvenue.
            context.read<AuthBloc>().add(AuthSignOutRequested());
          },
        ),
      ],
    );
  }
}
