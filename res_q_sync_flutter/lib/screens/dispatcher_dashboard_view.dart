import 'package:flutter/material.dart';
import 'package:res_q_sync_client/res_q_sync_client.dart';
import '../services/incident_service.dart';
import '../theme/app_theme.dart';
import '../widgets/incident_card.dart';
import '../widgets/live_indicator.dart';
import '../widgets/stats_overview.dart';

class DispatcherDashboardView extends StatefulWidget {
  final VoidCallback onOpenReporter;

  const DispatcherDashboardView({
    super.key,
    required this.onOpenReporter,
  });

  @override
  State<DispatcherDashboardView> createState() =>
      _DispatcherDashboardViewState();
}

class _DispatcherDashboardViewState extends State<DispatcherDashboardView> {
  final IncidentService _service = IncidentService();
  String _selectedStatusFilter =
      'all'; // 'all', 'pending', 'dispatched', 'resolved'
  String? _selectedPriorityFilter; // null, 'high', 'medium', 'low'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Incident> _filterIncidents(List<Incident> incidents) {
    return incidents.where((incident) {
      // Filter by status tab
      if (_selectedStatusFilter != 'all') {
        if (incident.status.toLowerCase() != _selectedStatusFilter) {
          return false;
        }
      }

      // Filter by priority chip
      if (_selectedPriorityFilter != null) {
        if (incident.priority.toLowerCase() != _selectedPriorityFilter) {
          return false;
        }
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final title = incident.title.toLowerCase();
        final desc = incident.description.toLowerCase();
        final responder = (incident.assignedResponder ?? '').toLowerCase();
        final id = '${incident.id ?? ''}';

        if (!title.contains(_searchQuery) &&
            !desc.contains(_searchQuery) &&
            !responder.contains(_searchQuery) &&
            !id.contains(_searchQuery)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void _showConflictAlert() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(
              Icons.sync_problem_rounded,
              color: Colors.white,
              size: 18,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Conflict: Incident updated by another dispatcher. Refreshing state...',
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.warningMedium,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleDispatch(int id, String responder) async {
    try {
      final success = await _service.dispatchIncident(
        id,
        responder,
        organizationId: _service.organizationId,
        role: 'dispatcher',
      );
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.infoLow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Incident #$id dispatched to $responder via WebSocket stream!',
                ),
              ],
            ),
            backgroundColor: const Color(0xFF131C31),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on IncidentConflictException {
      _showConflictAlert();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dispatch failed: $e'),
            backgroundColor: AppTheme.emergencyHigh,
          ),
        );
      }
    }
  }

  Future<void> _handleResolve(int id) async {
    try {
      final success = await _service.resolveIncident(
        id,
        organizationId: _service.organizationId,
        role: 'dispatcher',
      );
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.task_alt_rounded,
                  color: AppTheme.infoLow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text('Incident #$id marked as RESOLVED and broadcast.'),
              ],
            ),
            backgroundColor: const Color(0xFF131C31),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on IncidentConflictException {
      _showConflictAlert();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Resolve failed: $e'),
            backgroundColor: AppTheme.emergencyHigh,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final filteredList = _filterIncidents(_service.incidents);

        return RefreshIndicator(
          onRefresh: _service.fetchIncidents,
          color: AppTheme.primaryCyan,
          backgroundColor: AppTheme.navySurface,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Bar with Live Indicator & Action
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dispatcher Command Center',
                                style: theme.textTheme.displayLarge?.copyWith(
                                  fontSize: 24,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Real-time incident dispatch queue connected to Serverpod PostgreSQL backend.',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        LiveIndicator(
                          connectionState: _service.connectionState,
                        ),
                        const SizedBox(width: 12),
                        IconButton.filledTonal(
                          onPressed: _service.isLoading
                              ? null
                              : _service.fetchIncidents,
                          icon: _service.isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 20),
                          tooltip: 'Reload Incidents from Database',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Metrics Banner
                    StatsOverview(service: _service),
                    const SizedBox(height: 24),

                    // Controls Header: Search & Filters
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Search Input
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText:
                                  'Search by incident title, description, unit ID, or #ID...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppTheme.primaryCyan,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          _searchController.clear(),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Filter Segment Tabs
                          Row(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _buildStatusTab(
                                        'all',
                                        'All (${_service.totalCount})',
                                      ),
                                      const SizedBox(width: 8),
                                      _buildStatusTab(
                                        'pending',
                                        'Pending Dispatch (${_service.pendingCount})',
                                        badgeColor: AppTheme.warningMedium,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildStatusTab(
                                        'dispatched',
                                        'Dispatched (${_service.dispatchedCount})',
                                        badgeColor: AppTheme.dispatchedBlue,
                                      ),
                                      const SizedBox(width: 8),
                                      _buildStatusTab(
                                        'resolved',
                                        'Resolved (${_service.resolvedCount})',
                                        badgeColor: AppTheme.infoLow,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Priority Filter Chips
                          Row(
                            children: [
                              const Text(
                                'Priority:',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _buildPriorityFilterChip(null, 'Any'),
                              const SizedBox(width: 6),
                              _buildPriorityFilterChip(
                                'high',
                                'High',
                                AppTheme.emergencyHigh,
                              ),
                              const SizedBox(width: 6),
                              _buildPriorityFilterChip(
                                'medium',
                                'Medium',
                                AppTheme.warningMedium,
                              ),
                              const SizedBox(width: 6),
                              _buildPriorityFilterChip(
                                'low',
                                'Low',
                                AppTheme.infoLow,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section Heading with Count
                    Row(
                      children: [
                        Text(
                          _selectedStatusFilter == 'pending'
                              ? 'Pending Emergency Queue'
                              : (_selectedStatusFilter == 'dispatched'
                                    ? 'Active Dispatches in Progress'
                                    : (_selectedStatusFilter == 'resolved'
                                          ? 'Resolved Incidents'
                                          : 'Live Incident Feed')),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${filteredList.length} items',
                            style: const TextStyle(
                              color: AppTheme.primaryCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Incidents List
                    if (_service.isLoading && _service.incidents.isEmpty) ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48.0),
                          child: CircularProgressIndicator(
                            color: AppTheme.primaryCyan,
                          ),
                        ),
                      ),
                    ] else if (filteredList.isEmpty) ...[
                      _buildEmptyState(theme),
                    ] else ...[
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final incident = filteredList[index];
                          return IncidentCard(
                            key: ValueKey(incident.id ?? index),
                            incident: incident,
                            onDispatch: _handleDispatch,
                            onResolve: _handleResolve,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusTab(String status, String label, {Color? badgeColor}) {
    final isSelected = _selectedStatusFilter == status;

    return InkWell(
      onTap: () => setState(() => _selectedStatusFilter = status),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryCyan : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.primaryCyan : AppTheme.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0A0F1D) : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityFilterChip(
    String? priority,
    String label, [
    Color? color,
  ]) {
    final isSelected = _selectedPriorityFilter == priority;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedPriorityFilter = selected ? priority : null;
        });
      },
      selectedColor: (color ?? AppTheme.primaryCyan).withAlpha(40),
      side: BorderSide(
        color: isSelected
            ? (color ?? AppTheme.primaryCyan)
            : AppTheme.borderSubtle,
      ),
      labelStyle: TextStyle(
        color: isSelected ? (color ?? AppTheme.primaryCyan) : Colors.white60,
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.primaryCyan.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 40,
                color: AppTheme.primaryCyan,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedStatusFilter == 'pending'
                  ? 'No Pending Incidents in Queue'
                  : 'No Matching Incidents Found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'New incidents reported via the Reporter Portal will appear here live in real-time.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: widget.onOpenReporter,
              icon: const Icon(Icons.add_alert_rounded, size: 18),
              label: const Text('Open Incident Reporter Form'),
            ),
          ],
        ),
      ),
    );
  }
}
