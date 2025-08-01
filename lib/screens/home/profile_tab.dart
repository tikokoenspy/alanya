import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/online_indicator.dart';
import '../../utils/colors.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  // Utilisateur fictif pour la démo
  final User _currentUser = User(
    id: 'current_user',
    name: 'Ethan Carter',
    email: 'ethan.carter@example.com',
    phone: '+237 6 XX XX XX XX',
    profileImage: 'https://via.placeholder.com/150',
    about: 'Disponible',
    isOnline: true,
    lastSeen: DateTime.now(),
    status: UserStatus.available,
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildProfileHeader(),
          const SizedBox(height: 24),
          _buildStatusSection(),
          const SizedBox(height: 24),
          _buildAccountSection(),
          const SizedBox(height: 24),
          _buildLayersSection(),
          const SizedBox(height: 24),
          _buildSettingsSection(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              UserAvatar(
                imageUrl: _currentUser.profileImage,
                name: _currentUser.name,
                radius: 50,
                showBorder: true,
                borderColor: AppColors.primary,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: OnlineIndicator(
                  status: _currentUser.status,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _currentUser.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currentUser.status == UserStatus.available ? 'Disponible' : 'Occupé',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statut',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatusOption(
            icon: Icons.check_circle,
            label: 'Disponible',
            isSelected: _currentUser.status == UserStatus.available,
            color: AppColors.online,
            onTap: () => _updateStatus(UserStatus.available),
          ),
          _buildStatusOption(
            icon: Icons.schedule,
            label: 'Absent',
            isSelected: _currentUser.status == UserStatus.away,
            color: AppColors.away,
            onTap: () => _updateStatus(UserStatus.away),
          ),
          _buildStatusOption(
            icon: Icons.do_not_disturb,
            label: 'Ne pas déranger',
            isSelected: _currentUser.status == UserStatus.doNotDisturb,
            color: AppColors.busy,
            onTap: () => _updateStatus(UserStatus.doNotDisturb),
          ),
          _buildStatusOption(
            icon: Icons.work,
            label: 'Occupé',
            isSelected: _currentUser.status == UserStatus.busy,
            color: AppColors.error,
            onTap: () => _updateStatus(UserStatus.busy),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: color.withOpacity(0.3)) : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? color : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const Spacer(),
              if (isSelected)
                Icon(
                  Icons.check,
                  color: color,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Compte',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildAccountItem(
            icon: Icons.person,
            title: 'Informations personnelles',
            subtitle: 'Nom, email, téléphone',
            onTap: () => _navigateToPersonalInfo(),
          ),
          _buildAccountItem(
            icon: Icons.star,
            title: 'Premium',
            subtitle: 'Fonctionnalités avancées',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () => _upgradeToPremium(),
          ),
        ],
      ),
    );
  }

  Widget _buildLayersSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Layers',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildAccountItem(
            icon: Icons.chat,
            title: 'Chats favoris',
            subtitle: 'Conversations importantes',
            onTap: () => _navigateToFavoriteChats(),
          ),
          _buildAccountItem(
            icon: Icons.group,
            title: 'Groupes actifs',
            subtitle: 'Groupes de discussion',
            onTap: () => _navigateToActiveGroups(),
          ),
          _buildAccountItem(
            icon: Icons.file_download,
            title: 'Médias téléchargés',
            subtitle: 'Photos, vidéos, documents',
            onTap: () => _navigateToDownloads(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paramètres',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildAccountItem(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Sons, vibrations, badges',
            onTap: () => _navigateToNotifications(),
          ),
          _buildAccountItem(
            icon: Icons.privacy_tip,
            title: 'Confidentialité',
            subtitle: 'Sécurité et confidentialité',
            onTap: () => _navigateToPrivacy(),
          ),
          _buildAccountItem(
            icon: Icons.storage,
            title: 'Stockage',
            subtitle: 'Utilisation des données',
            onTap: () => _navigateToStorage(),
          ),
          _buildAccountItem(
            icon: Icons.help,
            title: 'Aide et support',
            subtitle: 'FAQ, contact, feedback',
            onTap: () => _navigateToHelp(),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ?? const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateStatus(UserStatus status) {
    setState(() {
      // Mise à jour du statut utilisateur
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Statut mis à jour: ${_getStatusText(status)}'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  String _getStatusText(UserStatus status) {
    switch (status) {
      case UserStatus.available:
        return 'Disponible';
      case UserStatus.busy:
        return 'Occupé';
      case UserStatus.away:
        return 'Absent';
      case UserStatus.doNotDisturb:
        return 'Ne pas déranger';
    }
  }

  void _navigateToPersonalInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des informations personnelles...')),
    );
  }

  void _upgradeToPremium() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de l\'upgrade Premium...')),
    );
  }

  void _navigateToFavoriteChats() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des chats favoris...')),
    );
  }

  void _navigateToActiveGroups() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des groupes actifs...')),
    );
  }

  void _navigateToDownloads() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des téléchargements...')),
    );
  }

  void _navigateToNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des paramètres de notifications...')),
    );
  }

  void _navigateToPrivacy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des paramètres de confidentialité...')),
    );
  }

  void _navigateToStorage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des paramètres de stockage...')),
    );
  }

  void _navigateToHelp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de l\'aide et support...')),
    );
  }
}