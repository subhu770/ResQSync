import 'dart:math';
import 'package:flutter/material.dart';
import '../models/incident_preset.dart';
import '../services/incident_service.dart';
import '../theme/app_theme.dart';

class ReporterView extends StatefulWidget {
  final VoidCallback onIncidentReported;

  const ReporterView({
    super.key,
    required this.onIncidentReported,
  });

  @override
  State<ReporterView> createState() => _ReporterViewState();
}

class _ReporterViewState extends State<ReporterView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  String _selectedPriority = 'high';
  bool _isSubmitting = false;
  String? _selectedLocationName;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Default initial coordinates (San Francisco civic center)
    _setCoordinates(37.7749, -122.4194, 'Downtown Metro Area');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _setCoordinates(double lat, double lng, [String? name]) {
    setState(() {
      _latController.text = lat.toStringAsFixed(6);
      _lngController.text = lng.toStringAsFixed(6);
      _selectedLocationName = name;
    });
  }

  void _simulateGpsJitter() {
    // Add small realistic GPS jitter (+- 0.005 deg ~ 500m)
    final double baseLat = double.tryParse(_latController.text) ?? 37.7749;
    final double baseLng = double.tryParse(_lngController.text) ?? -122.4194;

    final double jitterLat = baseLat + (_random.nextDouble() - 0.5) * 0.008;
    final double jitterLng = baseLng + (_random.nextDouble() - 0.5) * 0.008;

    _setCoordinates(jitterLat, jitterLng, 'Simulated Live GPS');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Simulated GPS refreshed: (${jitterLat.toStringAsFixed(4)}, ${jitterLng.toStringAsFixed(4)})',
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _applyPreset(IncidentPreset preset) {
    setState(() {
      _titleController.text = preset.title;
      _descriptionController.text = preset.description;
      _selectedPriority = preset.priority;
      _latController.text = preset.latitude.toStringAsFixed(6);
      _lngController.text = preset.longitude.toStringAsFixed(6);
      _selectedLocationName = preset.locationName;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Loaded template: "${preset.title}"'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitReport() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final double? lat = double.tryParse(_latController.text.trim());
    final double? lng = double.tryParse(_lngController.text.trim());

    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter valid numeric latitude and longitude coordinates.',
          ),
          backgroundColor: AppTheme.emergencyHigh,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final incident = await IncidentService().createIncident(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        latitude: lat,
        longitude: lng,
      );

      if (mounted) {
        // Clear inputs or reset form
        _titleController.clear();
        _descriptionController.clear();
        _simulateGpsJitter();

        // Show Success banner
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF131C31),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppTheme.infoLow, width: 1.5),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.infoLow,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text('Incident Logged & Broadcast!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Incident #${incident?.id ?? '---'} has been persisted to PostgreSQL and streamed in real-time to all connected dispatchers.',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Title: ${incident?.title ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Priority: ${incident?.priority.toUpperCase() ?? ''}',
                        style: const TextStyle(color: AppTheme.primaryCyan),
                      ),
                      Text(
                        'Status: ${incident?.status.toUpperCase() ?? ''}',
                        style: const TextStyle(color: AppTheme.warningMedium),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
                child: const Text('Stay in Reporter'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  widget.onIncidentReported();
                },
                icon: const Icon(Icons.dashboard_rounded, size: 16),
                label: const Text('View in Dispatcher'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit incident: $e'),
            backgroundColor: AppTheme.emergencyHigh,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryCyan.withAlpha(20),
                      AppTheme.cardSurface,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCyan.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.crisis_alert_rounded,
                        color: AppTheme.primaryCyan,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Incident Reporter',
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Report emergency events with GPS coordinates. Incidents immediately stream to dispatch units via WebSocket.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Quick Templates Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.flash_on_rounded,
                            size: 18,
                            color: AppTheme.warningMedium,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '1-Tap Emergency Templates',
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          const Text(
                            'Quick Demo Presets',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: IncidentPreset.emergencyTemplates.map((
                          template,
                        ) {
                          return ActionChip(
                            avatar: CircleAvatar(
                              radius: 6,
                              backgroundColor: template.priority == 'high'
                                  ? AppTheme.emergencyHigh
                                  : (template.priority == 'medium'
                                        ? AppTheme.warningMedium
                                        : AppTheme.infoLow),
                            ),
                            label: Text(
                              template.title,
                              style: const TextStyle(fontSize: 12),
                            ),
                            onPressed: () => _applyPreset(template),
                            backgroundColor: const Color(0xFF0F172A),
                            side: const BorderSide(
                              color: AppTheme.borderSubtle,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Main Reporting Form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Incident Details',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),

                        // Title Field
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Incident Title / Summary *',
                            hintText:
                                'e.g., Severe Traffic Collision at Elm & 5th',
                            prefixIcon: Icon(
                              Icons.title_rounded,
                              color: AppTheme.primaryCyan,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Incident title is required';
                            }
                            if (value.trim().length < 4) {
                              return 'Title must be at least 4 characters long';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Description Field
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Detailed Incident Description *',
                            hintText:
                                'Describe casualties, hazards, structure type, or required resources...',
                            prefixIcon: Icon(
                              Icons.notes_rounded,
                              color: AppTheme.primaryCyan,
                            ),
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Incident description is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Priority Selector
                        Text(
                          'Severity & Priority Level',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _buildPriorityOption(
                              'high',
                              'HIGH',
                              AppTheme.emergencyHigh,
                              Icons.warning_amber_rounded,
                            ),
                            const SizedBox(width: 12),
                            _buildPriorityOption(
                              'medium',
                              'MEDIUM',
                              AppTheme.warningMedium,
                              Icons.error_outline_rounded,
                            ),
                            const SizedBox(width: 12),
                            _buildPriorityOption(
                              'low',
                              'LOW',
                              AppTheme.infoLow,
                              Icons.info_outline_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Simulated GPS Coordinates
                        Row(
                          children: [
                            const Icon(
                              Icons.gps_fixed_rounded,
                              color: AppTheme.primaryCyan,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Simulated GPS Coordinates',
                              style: theme.textTheme.titleMedium,
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _simulateGpsJitter,
                              icon: const Icon(Icons.shuffle_rounded, size: 16),
                              label: const Text('Simulate Location Jitter'),
                            ),
                          ],
                        ),
                        if (_selectedLocationName != null) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Target Area: $_selectedLocationName',
                              style: const TextStyle(
                                color: AppTheme.primaryCyan,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _latController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Latitude (decimal degrees) *',
                                  hintText: 'e.g., 37.7749',
                                  prefixIcon: Icon(Icons.my_location_rounded),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Latitude required';
                                  }
                                  final num = double.tryParse(val.trim());
                                  if (num == null || num < -90 || num > 90) {
                                    return 'Invalid lat (-90 to 90)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _lngController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Longitude (decimal degrees) *',
                                  hintText: 'e.g., -122.4194',
                                  prefixIcon: Icon(Icons.explore_rounded),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Longitude required';
                                  }
                                  final num = double.tryParse(val.trim());
                                  if (num == null || num < -180 || num > 180) {
                                    return 'Invalid lng (-180 to 180)';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Location Preset Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: IncidentPreset.locationPresets.map((loc) {
                            return OutlinedButton.icon(
                              onPressed: () =>
                                  _setCoordinates(loc.lat, loc.lng, loc.name),
                              icon: const Icon(Icons.place_rounded, size: 13),
                              label: Text(
                                loc.name,
                                style: const TextStyle(fontSize: 11),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                side: const BorderSide(
                                  color: AppTheme.borderSubtle,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submitReport,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryCyan,
                              foregroundColor: const Color(0xFF0A0F1D),
                            ),
                            child: _isSubmitting
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.black,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Broadcasting to Dispatchers...',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.send_rounded, size: 20),
                                      SizedBox(width: 10),
                                      Text(
                                        'Dispatch Emergency Incident (Broadcast Live)',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityOption(
    String value,
    String label,
    Color color,
    IconData icon,
  ) {
    final isSelected = _selectedPriority == value;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedPriority = value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color.withAlpha(40) : const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : AppTheme.borderSubtle,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white60,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
