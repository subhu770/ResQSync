import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PriorityBadge extends StatelessWidget {
  final String priority;
  final bool isCompact;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final cleanPriority = priority.toLowerCase();
    Color color;
    Color bgColor;
    IconData icon;
    String label;

    switch (cleanPriority) {
      case 'high':
        color = AppTheme.emergencyHigh;
        bgColor = AppTheme.emergencyHighBg;
        icon = Icons.warning_amber_rounded;
        label = 'HIGH PRIORITY';
        break;
      case 'medium':
        color = AppTheme.warningMedium;
        bgColor = AppTheme.warningMediumBg;
        icon = Icons.error_outline_rounded;
        label = 'MEDIUM';
        break;
      case 'low':
      default:
        color = AppTheme.infoLow;
        bgColor = AppTheme.infoLowBg;
        icon = Icons.info_outline_rounded;
        label = 'LOW';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(120), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isCompact ? 13 : 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: isCompact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
