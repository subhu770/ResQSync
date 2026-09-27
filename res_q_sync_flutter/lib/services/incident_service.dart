import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:res_q_sync_client/res_q_sync_client.dart';
import '../client.dart';

/// Service managing real-time incident state, WebSocket stream subscriptions,
/// and dispatch operations.
class IncidentService extends ChangeNotifier {
  static final IncidentService _instance = IncidentService._internal();
  factory IncidentService() => _instance;
  IncidentService._internal();

  List<Incident> _incidents = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isStreamingConnected = false;
  StreamSubscription<Incident>? _subscription;
  Timer? _reconnectTimer;

  List<Incident> get incidents => List.unmodifiable(_incidents);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isStreamingConnected => _isStreamingConnected;

  // Stats computed getters
  int get totalCount => _incidents.length;
  int get pendingCount =>
      _incidents.where((i) => i.status.toLowerCase() == 'pending').length;
  int get dispatchedCount =>
      _incidents.where((i) => i.status.toLowerCase() == 'dispatched').length;
  int get resolvedCount =>
      _incidents.where((i) => i.status.toLowerCase() == 'resolved').length;
  int get highPriorityCount => _incidents
      .where(
        (i) =>
            i.priority.toLowerCase() == 'high' &&
            i.status.toLowerCase() != 'resolved',
      )
      .length;

  /// Initializes the service: loads active incidents and starts live streaming.
  Future<void> init() async {
    await fetchIncidents();
    _startStreaming();
  }

  /// Fetches incidents from Serverpod backend PostgreSQL database.
  Future<void> fetchIncidents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await client.incident.getIncidents();
      _incidents = List.from(data);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load incidents: $e';
      if (kDebugMode) {
        print('Error fetching incidents: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Establishes the real-time WebSocket stream listener with the backend.
  void _startStreaming() {
    _subscription?.cancel();
    try {
      _subscription = client.incident.watchIncidents().listen(
        (incident) {
          _isStreamingConnected = true;
          _handleIncomingIncident(incident);
        },
        onError: (err) {
          _isStreamingConnected = false;
          notifyListeners();
          _scheduleReconnect();
        },
        onDone: () {
          _isStreamingConnected = false;
          notifyListeners();
          _scheduleReconnect();
        },
      );
      _isStreamingConnected = true;
      notifyListeners();
    } catch (e) {
      _isStreamingConnected = false;
      notifyListeners();
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 4), () {
      _startStreaming();
    });
  }

  /// Handles incoming real-time incident event (either created or updated).
  void _handleIncomingIncident(Incident updated) {
    final index = _incidents.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      _incidents[index] = updated;
    } else {
      _incidents.insert(0, updated);
    }
    // Maintain descending order by reportedAt
    _incidents.sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    notifyListeners();
  }

  /// Reports a new incident to the server.
  Future<Incident?> createIncident({
    required String title,
    required String description,
    required String priority,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final newIncident = Incident(
        title: title,
        description: description,
        priority: priority.toLowerCase(),
        status: 'pending',
        latitude: latitude,
        longitude: longitude,
        reportedAt: DateTime.now().toUtc(),
      );

      final result = await client.incident.createIncident(newIncident);
      // Ensure local state reflects it immediately
      _handleIncomingIncident(result);
      return result;
    } catch (e) {
      _errorMessage = 'Failed to create incident: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Dispatches an incident to a specific responder unit.
  Future<bool> dispatchIncident(int incidentId, String responderName) async {
    try {
      final updated = await client.incident.updateIncidentStatus(
        incidentId,
        'dispatched',
        responderName,
      );
      if (updated != null) {
        _handleIncomingIncident(updated);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to dispatch incident: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Marks an incident as resolved.
  Future<bool> resolveIncident(int incidentId, {String? responderName}) async {
    try {
      final current = _incidents.firstWhere(
        (i) => i.id == incidentId,
        orElse: () => Incident(
          title: '',
          description: '',
          latitude: 0,
          longitude: 0,
          status: 'resolved',
          priority: 'low',
          reportedAt: DateTime.now().toUtc(),
        ),
      );

      final responder =
          responderName ?? current.assignedResponder ?? 'HQ Dispatch';

      final updated = await client.incident.updateIncidentStatus(
        incidentId,
        'resolved',
        responder,
      );
      if (updated != null) {
        _handleIncomingIncident(updated);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to resolve incident: $e';
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _reconnectTimer?.cancel();
    super.dispose();
  }
}
