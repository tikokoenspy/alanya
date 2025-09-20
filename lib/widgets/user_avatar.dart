// lib/widgets/user_avatar.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  final bool showBorder;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.radius = 20,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return CircleAvatar(
      radius: radius + (showBorder ? 2 : 0),
      backgroundColor: showBorder ? primaryColor : Colors.transparent,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: primaryColor.withOpacity(0.1),
        backgroundImage: (imageUrl != null && imageUrl!.isNotEmpty)
            ? CachedNetworkImageProvider(imageUrl!)
            : null,
        child: (imageUrl == null || imageUrl!.isEmpty)
            ? Text(
                _getInitials(name),
                style: TextStyle(
                  fontSize: radius * 0.7,
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}
