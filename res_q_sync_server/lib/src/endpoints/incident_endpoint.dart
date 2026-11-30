import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Endpoint for managing and streaming real-time emergency incidents.
class IncidentEndpoint extends Endpoint {
  static const String defaultOrganizationId = 'default-org';

  static String _normalizeOrgId(String organizationId) {
    final trimmed = organizationId.trim();
    return trimmed.isEmpty ? defaultOrganizationId : trimmed;
  }

  static String _channelForOrg(String organizationId) =>
      'incidents_${_normalizeOrgId(organizationId)}';

  /// Creates a new incident, persists it in PostgreSQL, and broadcasts
  /// the created incident in real-time to all connected dispatchers/listeners
  /// in the same organization.
  Future<Incident> createIncident(Session session, Incident incident) async {
    final orgId = _normalizeOrgId(incident.organizationId);
    final incidentToInsert = incident.copyWith(
      reportedAt: incident.reportedAt.isUtc
          ? incident.reportedAt
          : incident.reportedAt.toUtc(),
      status: incident.status.isEmpty ? 'pending' : incident.status,
      priority: incident.priority.isEmpty ? 'medium' : incident.priority,
      version: 1,
      organizationId: orgId,
    );

    final insertedIncident = await Incident.db.insertRow(
      session,
      incidentToInsert,
    );

    // Broadcast the newly created incident to the organization's channel
    await session.messages.postMessage(
      _channelForOrg(orgId),
      insertedIncident,
    );

    return insertedIncident;
  }

  /// Retrieves all incidents for [organizationId] ordered by reportedAt descending.
  Future<List<Incident>> getIncidents(
    Session session, {
    String organizationId = defaultOrganizationId,
  }) async {
    final orgId = _normalizeOrgId(organizationId);
    return await Incident.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.reportedAt.desc(),
    );
  }

  /// Updates the status and assigned responder of an incident using optimistic
  /// concurrency control ([expectedVersion]), organization scoping
  /// ([organizationId]), and role-based access control ([role] must be
  /// `'dispatcher'`), then broadcasts the updated incident to the org channel.
  ///
  /// Throws [IncidentConflictException] if the stored version does not match
  /// [expectedVersion].
  Future<Incident?> updateIncidentStatus(
    Session session,
    int id,
    String status,
    String responder,
    int expectedVersion, {
    String organizationId = defaultOrganizationId,
    String role = '',
  }) async {
    if (role.trim().toLowerCase() != 'dispatcher') {
      throw Exception(
        'Unauthorized: dispatcher role is required to update incident status.',
      );
    }

    final orgId = _normalizeOrgId(organizationId);
    final existing = await Incident.db.findById(session, id);
    if (existing == null) {
      return null;
    }

    if (existing.organizationId != orgId) {
      throw Exception(
        'Forbidden: incident #$id does not belong to organization "$orgId".',
      );
    }

    if (existing.version != expectedVersion) {
      throw IncidentConflictException(
        message:
            'Incident #$id was already modified by another dispatcher (expected v$expectedVersion, current v${existing.version}).',
        incidentId: id,
        expectedVersion: expectedVersion,
        currentVersion: existing.version,
      );
    }

    final updatedIncident = existing.copyWith(
      status: status,
      assignedResponder: responder.isNotEmpty ? responder : null,
      version: existing.version + 1,
    );

    final saved = await Incident.db.updateRow(
      session,
      updatedIncident,
    );

    // Broadcast the updated state to all connected listeners in the organization
    await session.messages.postMessage(
      _channelForOrg(orgId),
      saved,
    );

    return saved;
  }

  /// Real-time stream providing live incident updates (new incidents and status
  /// changes) for [organizationId] over WebSocket / Serverpod streaming.
  Stream<Incident> watchIncidents(
    Session session, {
    String organizationId = defaultOrganizationId,
  }) async* {
    final stream = session.messages.createStream<Incident>(
      _channelForOrg(organizationId),
    );
    await for (final incident in stream) {
      yield incident;
    }
  }
}
