import 'package:flutter/material.dart';
import '../services/incident_service.dart';
import '../theme/app_theme.dart';

class LiveIndicator extends StatefulWidget {
  final StreamingConnectionState connectionState;

  const LiveIndicator({
    super.key,
    required this.connectionState,
  });

  @override
  State<LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<LiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected =
        widget.connectionState == StreamingConnectionState.connected;
    final statusColor = switch (widget.connectionState) {
      StreamingConnectionState.connected => AppTheme.infoLow,
      StreamingConnectionState.connecting => AppTheme.warningMedium,
      StreamingConnectionState.disconnected => AppTheme.emergencyHigh,
    };
    final statusText = isConnected ? 'LIVE WS' : 'RECONNECTING...';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withAlpha(80),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor.withAlpha(
                    (_animation.value * 255).toInt(),
                  ),
                  boxShadow: isConnected
                      ? [
                          BoxShadow(
                            color: statusColor.withAlpha(150),
                            blurRadius: 6 * _animation.value,
                            spreadRadius: 1.5 * _animation.value,
                          ),
                        ]
                      : null,
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
