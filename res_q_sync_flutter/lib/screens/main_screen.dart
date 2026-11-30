import 'package:flutter/material.dart';
import '../services/incident_service.dart';
import '../theme/app_theme.dart';
import 'dispatcher_dashboard_view.dart';
import 'reporter_view.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentTabIndex = 0; // 0: Dispatcher Dashboard, 1: Reporter View
  final IncidentService _service = IncidentService();

  @override
  void initState() {
    super.initState();
    _service.init();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryCyan.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primaryCyan.withAlpha(120)),
              ),
              child: const Icon(
                Icons.emergency_share_rounded,
                color: AppTheme.primaryCyan,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'ResQ',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Sync',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        fontSize: 20,
                        color: AppTheme.primaryCyan,
                      ),
                    ),
                  ],
                ),
                const Text(
                  'REAL-TIME INCIDENT DISPATCH SYSTEM',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // View Switcher Segment Control
          Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTabButton(
                  index: 0,
                  label: 'Dispatcher Dashboard',
                  icon: Icons.dashboard_rounded,
                  badgeCount: _service.pendingCount,
                ),
                const SizedBox(width: 4),
                _buildTabButton(
                  index: 1,
                  label: 'Incident Reporter',
                  icon: Icons.add_alert_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          DispatcherDashboardView(
            onOpenReporter: () => setState(() => _currentTabIndex = 1),
          ),
          ReporterView(
            onIncidentReported: () => setState(() => _currentTabIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 720
          ? NavigationBar(
              selectedIndex: _currentTabIndex,
              onDestinationSelected: (idx) =>
                  setState(() => _currentTabIndex = idx),
              backgroundColor: const Color(0xFF0F172A),
              indicatorColor: AppTheme.primaryCyan.withAlpha(40),
              destinations: [
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: _service.pendingCount > 0,
                    label: Text('${_service.pendingCount}'),
                    child: const Icon(Icons.dashboard_outlined),
                  ),
                  selectedIcon: const Icon(
                    Icons.dashboard_rounded,
                    color: AppTheme.primaryCyan,
                  ),
                  label: 'Dispatcher',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.add_alert_outlined),
                  selectedIcon: Icon(
                    Icons.add_alert_rounded,
                    color: AppTheme.primaryCyan,
                  ),
                  label: 'Report Incident',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required IconData icon,
    int? badgeCount,
  }) {
    final isSelected = _currentTabIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentTabIndex = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryCyan : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? const Color(0xFF0A0F1D) : Colors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF0A0F1D) : Colors.white70,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            if (badgeCount != null && badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0A0F1D)
                      : AppTheme.warningMedium,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    color: isSelected ? AppTheme.primaryCyan : Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
