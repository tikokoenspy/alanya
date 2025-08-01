import 'package:flutter/material.dart';
import '../models/user.dart';
import '../utils/colors.dart';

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
        border: showBorder
            ? Border.all(
                color: AppColors.background,
                width: 2,
              )
            : null,
      ),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case UserStatus.available:
        return AppColors.online;
      case UserStatus.busy:
        return Colors.red;
      case UserStatus.away:
        return AppColors.away;
      case UserStatus.doNotDisturb:
        return Colors.red.shade800;
    }
  }
}
