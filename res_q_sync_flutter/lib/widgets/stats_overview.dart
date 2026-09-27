import 'package:flutter/material.dart';
import '../services/incident_service.dart';
import '../theme/app_theme.dart';

class StatsOverview extends StatelessWidget {
  final IncidentService service;

  const StatsOverview({
    super.key,
    required this.service,
  });

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
    bool isAlert = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF131C31),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAlert ? color.withAlpha(150) : AppTheme.borderSubtle,
          width: isAlert ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatCard(
            title: 'PENDING DISPATCH',
            count: service.pendingCount,
            color: AppTheme.warningMedium,
            icon: Icons.hourglass_top_rounded,
            isAlert: service.pendingCount > 0,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            title: 'ACTIVE DISPATCH',
            count: service.dispatchedCount,
            color: AppTheme.dispatchedBlue,
            icon: Icons.local_shipping_outlined,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            title: 'HIGH SEVERITY',
            count: service.highPriorityCount,
            color: AppTheme.emergencyHigh,
            icon: Icons.local_fire_department_rounded,
            isAlert: service.highPriorityCount > 0,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            title: 'RESOLVED',
            count: service.resolvedCount,
            color: AppTheme.infoLow,
            icon: Icons.task_alt_rounded,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            title: 'TOTAL LOGGED',
            count: service.totalCount,
            color: AppTheme.primaryCyan,
            icon: Icons.list_alt_rounded,
          ),
        ],
      ),
    );
  }
}
