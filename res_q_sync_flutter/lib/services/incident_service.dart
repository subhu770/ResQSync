import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:res_q_sync_client/res_q_sync_client.dart';
import '../client.dart';

/// WebSocket streaming connection lifecycle states.
enum StreamingConnectionState {
  connected,
  connecting,
  disconnected,
}

/// Service managing real-time incident state, WebSocket stream subscriptions,
/// authoritative snapshot reconciliation on reconnect, and dispatch operations.
class IncidentService extends ChangeNotifier {
  static final IncidentService _instance = IncidentService._internal();
  factory IncidentService() => _instance;
  IncidentService._internal();

  static const Duration _baseReconnectDelay = Duration(seconds: 1);
  static const Duration _maxReconnectDelay = Duration(seconds: 30);
  static const Duration _stabilityResetDelay = Duration(seconds: 5);

  final String _organizationId = 'default-org';
  final String _currentRole = 'dispatcher';
  List<Incident> _incidents = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamingConnectionState _connectionState =
      StreamingConnectionState.disconnected;
  StreamSubscription<Incident>? _subscription;
  Timer? _reconnectTimer;
  Timer? _stabilityTimer;
  int _reconnectAttempt = 0;
  bool _isSyncing = false;
  bool _hasConnectedOnce = false;
  bool _isDisposed = false;
  bool _isInitialized = false;
  void Function(bool)? _connectivityListener;

  String get organizationId => _organizationId;
  String get currentRole => _currentRole;
  List<Incident> get incidents => List.unmodifiable(_incidents);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  StreamingConnectionState get connectionState => _connectionState;
  bool get isStreamingConnected =>
      _connectionState == StreamingConnectionState.connected;
  bool get isReconnecting =>
      _hasConnectedOnce &&
      _connectionState != StreamingConnectionState.connected;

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

  /// Initializes the service: attaches connectivity listener and executes the
  /// initial snapshot reconciliation + WebSocket stream subscription.
  Future<void> init() async {
    if (_isInitialized || _isDisposed) return;
    _isInitialized = true;

    _connectivityListener = (bool hasConnectivity) {
      if (_isDisposed) return;
      if (hasConnectivity &&
          _connectionState != StreamingConnectionState.connected &&
          !_isSyncing) {
        _reconnectTimer?.cancel();
        _reconnectAttempt = 0;
        unawaited(_connectAndReconcile());
      } else if (!hasConnectivity &&
          _connectionState != StreamingConnectionState.disconnected) {
        _stabilityTimer?.cancel();
        _setConnectionState(StreamingConnectionState.disconnected);
      }
    };
    client.connectivityMonitor?.addListener(_connectivityListener!);

    await _connectAndReconcile();
  }

  void _setConnectionState(StreamingConnectionState nextState) {
    if (_connectionState == nextState) return;
    _connectionState = nextState;
    if (nextState == StreamingConnectionState.connected) {
      _hasConnectedOnce = true;
    }
    notifyListeners();
  }

  /// Replaces local state with the authoritative database snapshot,
  /// deduplicating by incident ID and sorting newest-first.
  void _reconcileSnapshot(List<Incident> snapshot) {
    final byId = <int, Incident>{};
    final withoutId = <Incident>[];

    for (final item in snapshot) {
      final id = item.id;
      if (id != null) {
        byId[id] = item;
      } else {
        withoutId.add(item);
      }
    }

    _incidents = [...byId.values, ...withoutId]
      ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
  }

  /// Fetches incidents for [_organizationId] from Serverpod backend PostgreSQL database.
  Future<void> fetchIncidents() async {
    if (_isDisposed) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await client.incident.getIncidents(
        organizationId: _organizationId,
      );
      if (_isDisposed) return;
      _reconcileSnapshot(data);
      _errorMessage = null;
    } catch (e) {
      if (_isDisposed) return;
      _errorMessage = 'Failed to load incidents: $e';
      if (kDebugMode) {
        print('Error fetching incidents: $e');
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Executes the Snapshot Reconciliation Handshake whenever connecting or
  /// reconnecting after a WebSocket drop:
  /// 1. Fetches the authoritative snapshot via `client.incident.getIncidents()`
  ///    so any events missed during downtime are reconciled.
  /// 2. Cleanly cancels any stale subscription and re-subscribes to
  ///    `client.incident.watchIncidents()`.
  Future<void> _connectAndReconcile() async {
    if (_isDisposed || _isSyncing) return;
    _isSyncing = true;
    _reconnectTimer?.cancel();
    _stabilityTimer?.cancel();
    _setConnectionState(StreamingConnectionState.connecting);

    // Cancel any existing stream before fetching snapshot so stale stream
    // callbacks cannot race with reconciliation.
    await _subscription?.cancel();
    _subscription = null;

    try {
      // Step 1: Authoritative database snapshot fetch
      await fetchIncidents();
      if (_isDisposed) return;

      if (_errorMessage != null) {
        _setConnectionState(StreamingConnectionState.disconnected);
        _scheduleReconnect();
        return;
      }

      // Step 2: Re-subscribe to live WebSocket stream
      _subscribeToIncidentStream();
    } finally {
      _isSyncing = false;
    }
  }

  /// Subscribes to the live `watchIncidents` WebSocket stream and tracks
  /// connection health with exponential-backoff recovery on drop.
  void _subscribeToIncidentStream() {
    if (_isDisposed) return;
    _subscription?.cancel();

    try {
      _subscription = client.incident
          .watchIncidents(organizationId: _organizationId)
          .listen(
        (incident) {
          if (_isDisposed) return;
          _reconnectAttempt = 0;
          _setConnectionState(StreamingConnectionState.connected);
          _handleIncomingIncident(incident);
        },
        onError: (err) {
          if (_isDisposed) return;
          if (kDebugMode) {
            print('Incident stream error: $err');
          }
          _handleStreamDrop();
        },
        onDone: () {
          if (_isDisposed) return;
          _handleStreamDrop();
        },
      );

      _setConnectionState(StreamingConnectionState.connected);
      _stabilityTimer?.cancel();
      _stabilityTimer = Timer(_stabilityResetDelay, () {
        if (!_isDisposed &&
            _connectionState == StreamingConnectionState.connected) {
          _reconnectAttempt = 0;
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('Failed to subscribe to incident stream: $e');
      }
      _handleStreamDrop();
    }
  }

  void _handleStreamDrop() {
    _stabilityTimer?.cancel();
    _subscription = null;
    _setConnectionState(StreamingConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_isDisposed) return;
    _reconnectTimer?.cancel();

    final shift = _reconnectAttempt.clamp(0, 5);
    final delaySeconds = (_baseReconnectDelay.inSeconds * (1 << shift)).clamp(
      _baseReconnectDelay.inSeconds,
      _maxReconnectDelay.inSeconds,
    );
    _reconnectAttempt++;

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!_isDisposed) {
        unawaited(_connectAndReconcile());
      }
    });
  }

  /// Handles incoming real-time incident event (either created or updated),
  /// merging by `incident.id` to avoid duplicates.
  void _handleIncomingIncident(Incident updated) {
    final index = updated.id != null
        ? _incidents.indexWhere((i) => i.id == updated.id)
        : -1;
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
        organizationId: _organizationId,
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

  /// Dispatches an incident to a specific responder unit using optimistic
  /// concurrency control and role/organization context.
  Future<bool> dispatchIncident(
    int incidentId,
    String responderName, {
    int? expectedVersion,
    String? organizationId,
    String? role,
  }) {
    return _updateStatusWithOcc(
      incidentId: incidentId,
      status: 'dispatched',
      responder: responderName,
      expectedVersion: expectedVersion,
      organizationId: organizationId,
      role: role,
      actionLabel: 'dispatch',
    );
  }

  /// Marks an incident as resolved using optimistic concurrency control and
  /// role/organization context.
  Future<bool> resolveIncident(
    int incidentId, {
    String? responderName,
    int? expectedVersion,
    String? organizationId,
    String? role,
  }) {
    final current = _findIncidentById(incidentId);
    final responder =
        responderName ?? current?.assignedResponder ?? 'HQ Dispatch';

    return _updateStatusWithOcc(
      incidentId: incidentId,
      status: 'resolved',
      responder: responder,
      expectedVersion: expectedVersion ?? current?.version,
      organizationId: organizationId,
      role: role,
      actionLabel: 'resolve',
    );
  }

  Incident? _findIncidentById(int incidentId) {
    for (final incident in _incidents) {
      if (incident.id == incidentId) {
        return incident;
      }
    }
    return null;
  }

  Future<bool> _updateStatusWithOcc({
    required int incidentId,
    required String status,
    required String responder,
    int? expectedVersion,
    String? organizationId,
    String? role,
    required String actionLabel,
  }) async {
    final version =
        expectedVersion ?? _findIncidentById(incidentId)?.version ?? 1;
    final effectiveOrgId = organizationId ?? _organizationId;
    final effectiveRole = role ?? _currentRole;

    try {
      final updated = await client.incident.updateIncidentStatus(
        incidentId,
        status,
        responder,
        version,
        organizationId: effectiveOrgId,
        role: effectiveRole,
      );
      if (updated != null) {
        _handleIncomingIncident(updated);
        return true;
      }
      return false;
    } on IncidentConflictException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      // Reconcile local state immediately with authoritative DB snapshot.
      await fetchIncidents();
      rethrow;
    } catch (e) {
      _errorMessage = 'Failed to $actionLabel incident: $e';
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _isInitialized = false;
    _subscription?.cancel();
    _subscription = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _stabilityTimer?.cancel();
    _stabilityTimer = null;
    if (_connectivityListener != null) {
      client.connectivityMonitor?.removeListener(_connectivityListener!);
      _connectivityListener = null;
    }
    super.dispose();
  }
}
