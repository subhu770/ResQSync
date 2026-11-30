import 'package:res_q_sync_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Incident endpoint', (sessionBuilder, endpoints) {
    test(
      'when creating an incident then it is saved and returned with id',
      () async {
        final incident = Incident(
          title: 'Structure Fire Report',
          description:
              'Heavy smoke observed on 2nd floor of residential building.',
          latitude: 37.7749,
          longitude: -122.4194,
          status: 'pending',
          priority: 'high',
          reportedAt: DateTime.now().toUtc(),
        );

        final created = await endpoints.incident.createIncident(
          sessionBuilder,
          incident,
        );

        expect(created.id, isNotNull);
        expect(created.title, 'Structure Fire Report');
        expect(created.status, 'pending');
        expect(created.priority, 'high');
        expect(created.latitude, 37.7749);
        expect(created.longitude, -122.4194);
      },
    );

    test(
      'when retrieving incidents then they are returned ordered by reportedAt desc',
      () async {
        final now = DateTime.now().toUtc();

        final incidentOlder = Incident(
          title: 'Minor Traffic Accident',
          description: 'Fender bender at 4th and Main.',
          latitude: 37.7833,
          longitude: -122.4167,
          status: 'pending',
          priority: 'low',
          reportedAt: now.subtract(const Duration(minutes: 10)),
        );

        final incidentNewer = Incident(
          title: 'Medical Emergency',
          description: 'Cardiac distress reported at city park.',
          latitude: 37.7690,
          longitude: -122.4467,
          status: 'pending',
          priority: 'high',
          reportedAt: now,
        );

        await endpoints.incident.createIncident(sessionBuilder, incidentOlder);
        await endpoints.incident.createIncident(sessionBuilder, incidentNewer);

        final incidents = await endpoints.incident.getIncidents(
          sessionBuilder,
          organizationId: 'default-org',
        );
        expect(incidents, isNotEmpty);

        // Verify descending order
        for (int i = 0; i < incidents.length - 1; i++) {
          expect(
            incidents[i].reportedAt.isAfter(incidents[i + 1].reportedAt) ||
                incidents[i].reportedAt.isAtSameMomentAs(
                  incidents[i + 1].reportedAt,
                ),
            isTrue,
          );
        }
      },
    );

    test(
      'when updating incident status then updated fields are persisted',
      () async {
        final incident = Incident(
          title: 'Water Main Break',
          description: 'Flooding intersection on Elm St.',
          latitude: 37.7550,
          longitude: -122.4200,
          status: 'pending',
          priority: 'medium',
          reportedAt: DateTime.now().toUtc(),
        );

        final created = await endpoints.incident.createIncident(
          sessionBuilder,
          incident,
        );
        expect(created.id, isNotNull);
        expect(created.version, 1);

        final updated = await endpoints.incident.updateIncidentStatus(
          sessionBuilder,
          created.id!,
          'dispatched',
          'Unit-Echo-4',
          created.version,
          organizationId: created.organizationId,
          role: 'dispatcher',
        );

        expect(updated, isNotNull);
        expect(updated!.id, created.id);
        expect(updated.status, 'dispatched');
        expect(updated.assignedResponder, 'Unit-Echo-4');
        expect(updated.version, 2);

        // Non-dispatcher role must be rejected
        await expectLater(
          endpoints.incident.updateIncidentStatus(
            sessionBuilder,
            created.id!,
            'resolved',
            'Unit-Echo-5',
            updated.version,
            organizationId: created.organizationId,
            role: 'reporter',
          ),
          throwsA(isA<Exception>()),
        );

        // Stale version update must throw IncidentConflictException
        await expectLater(
          endpoints.incident.updateIncidentStatus(
            sessionBuilder,
            created.id!,
            'resolved',
            'Unit-Echo-5',
            created.version,
            organizationId: created.organizationId,
            role: 'dispatcher',
          ),
          throwsA(isA<IncidentConflictException>()),
        );
      },
    );
  });
}
