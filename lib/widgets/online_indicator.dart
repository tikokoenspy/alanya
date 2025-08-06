//---> PATH: lib/widgets/online_indicator.dart
// [REMPLACEZ L'INTÉGRALITÉ DE CE FICHIER]

import 'package:flutter/material.dart';
import '../models/user.dart';
import '../utils/colors.dart';

/// Affiche un indicateur visuel du statut d'un utilisateur (en ligne, absent, etc.).
class OnlineIndicator extends StatelessWidget {
  final UserStatus status;
  final double size;
  final bool showBorder;

  const OnlineIndicator({
    super.key,
    required this.status,
    this.size = 12,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _getStatusColor(),
        shape: BoxShape.circle,
        // La bordure utilise la couleur de fond de l'écran pour créer un effet de "découpe".
        border: showBorder
            ? Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 2,
              )
            : null,
      ),
    );
  }

  /// Retourne la couleur correspondante au statut de l'utilisateur.
  Color _getStatusColor() {
    switch (status) {
      case UserStatus.available:
        return AppColors.online;
      case UserStatus.busy:
        return AppColors.busy;
      case UserStatus.away:
        return AppColors.away;
      case UserStatus.doNotDisturb:
        return AppColors.busy; // Souvent la même couleur que "occupé"
    }
  }
}