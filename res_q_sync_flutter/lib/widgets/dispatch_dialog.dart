import 'package:flutter/material.dart';
import 'package:res_q_sync_client/res_q_sync_client.dart';
import '../theme/app_theme.dart';

class DispatchDialog extends StatefulWidget {
  final Incident incident;
  final Function(String responderName) onDispatch;

  const DispatchDialog({
    super.key,
    required this.incident,
    required this.onDispatch,
  });

  @override
  State<DispatchDialog> createState() => _DispatchDialogState();
}

class _DispatchDialogState extends State<DispatchDialog> {
  final _responderController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  final List<String> _quickUnits = const [
    'Squad-1 Alpha (EMS)',
    'Engine-4 Fire & Rescue',
    'Medic-08 Intensive',
    'Patrol-12 Tactical',
    'HazMat Unit-3',
    'Air-Rescue Helicopter 2',
  ];

  @override
  void initState() {
    super.initState();
    _responderController.text = _quickUnits[0];
  }

  @override
  void dispose() {
    _responderController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isSubmitting = true);
      widget.onDispatch(_responderController.text.trim());
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderSubtle, width: 1),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.dispatchedBlue.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      color: AppTheme.dispatchedBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dispatch Response Unit',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Assign unit to Incident #${widget.incident.id ?? '---'}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.incident.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Location: ${widget.incident.latitude.toStringAsFixed(4)}, ${widget.incident.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Quick Select Response Unit:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickUnits.map((unit) {
                  final isSelected = _responderController.text == unit;
                  return ChoiceChip(
                    label: Text(unit),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _responderController.text = unit;
                        });
                      }
                    },
                    selectedColor: AppTheme.primaryCyan.withAlpha(40),
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryCyan
                          : AppTheme.borderSubtle,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryCyan : Colors.white70,
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _responderController,
                decoration: const InputDecoration(
                  labelText: 'Responder Unit / Call Sign',
                  hintText: 'e.g., Rescue-Alpha-1',
                  prefixIcon: Icon(
                    Icons.badge_outlined,
                    color: AppTheme.primaryCyan,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter or select a responder unit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isSubmitting ? 'Dispatching...' : 'Confirm Dispatch',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
