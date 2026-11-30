/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Incident
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Incident._({
    this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.priority,
    required this.reportedAt,
    this.assignedResponder,
    int? version,
    String? organizationId,
  }) : version = version ?? 1,
       organizationId = organizationId ?? 'default-org';

  factory Incident({
    int? id,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String status,
    required String priority,
    required DateTime reportedAt,
    String? assignedResponder,
    int? version,
    String? organizationId,
  }) = _IncidentImpl;

  factory Incident.fromJson(Map<String, dynamic> jsonSerialization) {
    return Incident(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      status: jsonSerialization['status'] as String,
      priority: jsonSerialization['priority'] as String,
      reportedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['reportedAt'],
      ),
      assignedResponder: jsonSerialization['assignedResponder'] as String?,
      version: jsonSerialization['version'] as int?,
      organizationId: jsonSerialization['organizationId'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String description;

  double latitude;

  double longitude;

  String status;

  String priority;

  DateTime reportedAt;

  String? assignedResponder;

  int version;

  String organizationId;

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Incident copyWith({
    int? id,
    String? title,
    String? description,
    double? latitude,
    double? longitude,
    String? status,
    String? priority,
    DateTime? reportedAt,
    String? assignedResponder,
    int? version,
    String? organizationId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'priority': priority,
      'reportedAt': reportedAt.toJson(),
      if (assignedResponder != null) 'assignedResponder': assignedResponder,
      'version': version,
      'organizationId': organizationId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'priority': priority,
      'reportedAt': reportedAt.toJson(),
      if (assignedResponder != null) 'assignedResponder': assignedResponder,
      'version': version,
      'organizationId': organizationId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IncidentImpl extends Incident {
  _IncidentImpl({
    int? id,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String status,
    required String priority,
    required DateTime reportedAt,
    String? assignedResponder,
    int? version,
    String? organizationId,
  }) : super._(
         id: id,
         title: title,
         description: description,
         latitude: latitude,
         longitude: longitude,
         status: status,
         priority: priority,
         reportedAt: reportedAt,
         assignedResponder: assignedResponder,
         version: version,
         organizationId: organizationId,
       );

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Incident copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    double? latitude,
    double? longitude,
    String? status,
    String? priority,
    DateTime? reportedAt,
    Object? assignedResponder = _Undefined,
    int? version,
    String? organizationId,
  }) {
    return Incident(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reportedAt: reportedAt ?? this.reportedAt,
      assignedResponder: assignedResponder is String?
          ? assignedResponder
          : this.assignedResponder,
      version: version ?? this.version,
      organizationId: organizationId ?? this.organizationId,
    );
  }
}
