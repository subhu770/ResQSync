import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:res_q_sync_client/res_q_sync_client.dart';
import '../theme/app_theme.dart';
import 'dispatch_dialog.dart';
import 'priority_badge.dart';
import 'status_badge.dart';

class IncidentCard extends StatelessWidget {
  final Incident incident;
  final Function(int id, String responder) onDispatch;
  final Function(int id) onResolve;

  const IncidentCard({
    super.key,
    required this.incident,
    required this.onDispatch,
    required this.onResolve,
  });

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now().toUtc();
    final reported = dt.toUtc();
    final difference = now.difference(reported);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ${difference.inMinutes % 60}m ago';
    } else {
      return '${reported.month}/${reported.day} ${reported.hour.toString().padLeft(2, '0')}:${reported.minute.toString().padLeft(2, '0')} UTC';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = incident.status.toLowerCase() == 'pending';
    final isDispatched = incident.status.toLowerCase() == 'dispatched';
    final isResolved = incident.status.toLowerCase() == 'resolved';
    final isHighPriority = incident.priority.toLowerCase() == 'high';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isHighPriority && !isResolved
              ? AppTheme.emergencyHigh.withAlpha(160)
              : AppTheme.borderSubtle,
          width: isHighPriority && !isResolved ? 1.5 : 1,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isHighPriority && !isResolved
              ? LinearGradient(
                  colors: [
                    AppTheme.emergencyHigh.withAlpha(20),
                    Colors.transparent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Priority badge, ID, Status, Timestamp
            Row(
              children: [
                PriorityBadge(priority: incident.priority),
                const SizedBox(width: 8),
                StatusBadge(status: incident.status),
                const Spacer(),
                Text(
                  '#${incident.id ?? '---'}',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.schedule, size: 13, color: Colors.white38),
                const SizedBox(width: 4),
                Text(
                  _formatTimestamp(incident.reportedAt),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Title & Description
            Text(
              incident.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              incident.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Location Bar & Assigned Responder Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: AppTheme.primaryCyan,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'GPS: ${incident.latitude.toStringAsFixed(4)}, ${incident.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 12,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(
                          text: '${incident.latitude}, ${incident.longitude}',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Coordinates copied to clipboard'),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: Colors.white38,
                    ),
                  ),
                  const Spacer(),
                  if (incident.assignedResponder != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.dispatchedBlue.withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 12,
                            color: AppTheme.dispatchedBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            incident.assignedResponder!,
                            style: const TextStyle(
                              color: AppTheme.dispatchedBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Actions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isPending) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => DispatchDialog(
                          incident: incident,
                          onDispatch: (responder) {
                            if (incident.id != null) {
                              onDispatch(incident.id!, responder);
                            }
                          },
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryCyan,
                      foregroundColor: const Color(0xFF0A0F1D),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.local_shipping_rounded, size: 17),
                    label: const Text(
                      'Accept / Dispatch',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ] else if (isDispatched) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => DispatchDialog(
                          incident: incident,
                          onDispatch: (responder) {
                            if (incident.id != null) {
                              onDispatch(incident.id!, responder);
                            }
                          },
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text(
                      'Reassign Unit',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (incident.id != null) {
                        onResolve(incident.id!);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.infoLow,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 17),
                    label: const Text(
                      'Mark Resolved',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.resolvedGray.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.done_all_rounded,
                          size: 14,
                          color: AppTheme.resolvedGray,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Incident Cleared & Closed',
                          style: TextStyle(
                            color: AppTheme.resolvedGray,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
