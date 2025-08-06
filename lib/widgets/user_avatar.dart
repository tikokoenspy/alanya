//---> PATH: lib/widgets/user_avatar.dart
// [REMPLACEZ L'INTÉGRALITÉ DE CE FICHIER]

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Un widget réutilisable pour afficher l'avatar d'un utilisateur.
///
/// Il gère l'affichage d'une image réseau, ou des initiales de l'utilisateur
/// si aucune image n'est fournie.
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  final bool showBorder;
  final Color? borderColor;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.radius = 20,
    this.showBorder = false,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    // Récupère les couleurs du thème actuel pour garantir la cohérence.
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      decoration: showBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor ?? primaryColor,
                width: 2,
              ),
            )
          : null,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: primaryColor.withOpacity(0.1),
        backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImageProvider(imageUrl!)
            : null,
        child: imageUrl == null || imageUrl!.isEmpty
            ? Text(
                _getInitials(name),
                style: TextStyle(
                  fontSize: radius * 0.6,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              )
            : null,
      ),
    );
  }

  /// Une fonction utilitaire pour extraire les initiales d'un nom.
  String _getInitials(String name) {
    final parts = name.trim().split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }
}