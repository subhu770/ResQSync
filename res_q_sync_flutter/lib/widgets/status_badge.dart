import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isCompact;

  const StatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final cleanStatus = status.toLowerCase();
    Color color;
    Color bgColor;
    IconData icon;
    String label;

    switch (cleanStatus) {
      case 'dispatched':
        color = AppTheme.dispatchedBlue;
        bgColor = AppTheme.dispatchedBlueBg;
        icon = Icons.local_shipping_outlined;
        label = 'DISPATCHED';
        break;
      case 'resolved':
        color = AppTheme.resolvedGray;
        bgColor = AppTheme.resolvedGrayBg;
        icon = Icons.check_circle_outline_rounded;
        label = 'RESOLVED';
        break;
      case 'pending':
      default:
        color = AppTheme.warningMedium;
        bgColor = AppTheme.warningMediumBg;
        icon = Icons.hourglass_top_rounded;
        label = 'PENDING';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(90), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isCompact ? 12 : 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: isCompact ? 10 : 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
