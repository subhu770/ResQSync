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

abstract class IncidentConflictException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  IncidentConflictException._({
    required this.message,
    required this.incidentId,
    required this.expectedVersion,
    required this.currentVersion,
  });

  factory IncidentConflictException({
    required String message,
    required int incidentId,
    required int expectedVersion,
    required int currentVersion,
  }) = _IncidentConflictExceptionImpl;

  factory IncidentConflictException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return IncidentConflictException(
      message: jsonSerialization['message'] as String,
      incidentId: jsonSerialization['incidentId'] as int,
      expectedVersion: jsonSerialization['expectedVersion'] as int,
      currentVersion: jsonSerialization['currentVersion'] as int,
    );
  }

  String message;

  int incidentId;

  int expectedVersion;

  int currentVersion;

  /// Returns a shallow copy of this [IncidentConflictException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IncidentConflictException copyWith({
    String? message,
    int? incidentId,
    int? expectedVersion,
    int? currentVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IncidentConflictException',
      'message': message,
      'incidentId': incidentId,
      'expectedVersion': expectedVersion,
      'currentVersion': currentVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IncidentConflictException',
      'message': message,
      'incidentId': incidentId,
      'expectedVersion': expectedVersion,
      'currentVersion': currentVersion,
    };
  }

  @override
  String toString() {
    return 'IncidentConflictException(message: $message, incidentId: $incidentId, expectedVersion: $expectedVersion, currentVersion: $currentVersion)';
  }
}

class _IncidentConflictExceptionImpl extends IncidentConflictException {
  _IncidentConflictExceptionImpl({
    required String message,
    required int incidentId,
    required int expectedVersion,
    required int currentVersion,
  }) : super._(
         message: message,
         incidentId: incidentId,
         expectedVersion: expectedVersion,
         currentVersion: currentVersion,
       );

  /// Returns a shallow copy of this [IncidentConflictException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IncidentConflictException copyWith({
    String? message,
    int? incidentId,
    int? expectedVersion,
    int? currentVersion,
  }) {
    return IncidentConflictException(
      message: message ?? this.message,
      incidentId: incidentId ?? this.incidentId,
      expectedVersion: expectedVersion ?? this.expectedVersion,
      currentVersion: currentVersion ?? this.currentVersion,
    );
  }
}
