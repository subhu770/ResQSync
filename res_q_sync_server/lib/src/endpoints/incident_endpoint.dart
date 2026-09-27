import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Endpoint for managing and streaming real-time emergency incidents.
class IncidentEndpoint extends Endpoint {
  static const String incidentChannel = 'incidents';

  /// Creates a new incident, persists it in PostgreSQL, and broadcasts
  /// the created incident in real-time to all connected dispatchers/listeners.
  Future<Incident> createIncident(Session session, Incident incident) async {
    final incidentToInsert = incident.copyWith(
      reportedAt: incident.reportedAt.isUtc
          ? incident.reportedAt
          : incident.reportedAt.toUtc(),
      status: incident.status.isEmpty ? 'pending' : incident.status,
      priority: incident.priority.isEmpty ? 'medium' : incident.priority,
    );

    final insertedIncident = await Incident.db.insertRow(
      session,
      incidentToInsert,
    );

    // Broadcast the newly created incident via Serverpod message central
    await session.messages.postMessage(
      incidentChannel,
      insertedIncident,
    );

    return insertedIncident;
  }

  /// Retrieves all active/active-state incidents ordered by reportedAt descending.
  Future<List<Incident>> getIncidents(Session session) async {
    return await Incident.db.find(
      session,
      orderBy: (t) => t.reportedAt.desc(),
    );
  }

  /// Updates the status and assigned responder of an incident and broadcasts
  /// the updated incident in real-time.
  Future<Incident?> updateIncidentStatus(
    Session session,
    int id,
    String status,
    String responder,
  ) async {
    final existing = await Incident.db.findById(session, id);
    if (existing == null) {
      return null;
    }

    final updatedIncident = existing.copyWith(
      status: status,
      assignedResponder: responder.isNotEmpty ? responder : null,
    );

    final saved = await Incident.db.updateRow(
      session,
      updatedIncident,
    );

    // Broadcast the updated state to all connected listeners
    await session.messages.postMessage(
      incidentChannel,
      saved,
    );

    return saved;
  }

  /// Real-time stream providing live incident updates (new incidents and status changes)
  /// to subscribed clients over WebSocket / Serverpod streaming.
  Stream<Incident> watchIncidents(Session session) async* {
    final stream = session.messages.createStream<Incident>(incidentChannel);
    await for (final incident in stream) {
      yield incident;
    }
  }
}
