# ResQSync - Real-Time Emergency Incident Dispatch Platform

ResQSync is a full-stack real-time emergency incident dispatch platform built with **Flutter** (Frontend) and **Serverpod** (Dart backend with PostgreSQL and real-time streaming).

## Architecture Overview

1. **`res_q_sync_server`**:
   - Dart backend powered by Serverpod.
   - Core Entity: `Incident` mapped to PostgreSQL table `incident` (`lib/src/models/incident.spy.yaml`).
   - Server Endpoints: `IncidentEndpoint` (`lib/src/endpoints/incident_endpoint.dart`):
     - `createIncident(Session session, Incident incident)`: Persists incident to PostgreSQL and broadcasts live update event via Serverpod message central.
     - `getIncidents(Session session)`: Returns all active incidents sorted by `reportedAt` descending.
     - `updateIncidentStatus(Session session, int id, String status, String responder)`: Updates state (e.g. dispatched/resolved) with responder details and broadcasts live update event.
     - `watchIncidents(Session session)`: Real-time WebSocket streaming endpoint for connected Flutter dispatchers and clients.
   - PostgreSQL Database Migrations: `migrations/20260927174538983/`

2. **`res_q_sync_client`**:
   - Auto-generated Serverpod client communicating with backend endpoints and managing streaming WebSockets.

3. **`res_q_sync_flutter`**:
   - Flutter emergency dispatch app with command-center dark mode styling.
   - Views:
     - **Dispatcher Dashboard**: Real-time incident feed, filter tabs (All, Pending, Dispatched, Resolved), priority chips, live search, operational stats, and quick "Accept / Dispatch" & "Mark Resolved" action triggers.
     - **Reporter Portal**: 1-Tap incident templates, dynamic simulated GPS coordinates with jitter generator, severity selector, and instant broadcast submission.

## Development Workflow & Checklist

- `dart analyze` (CLI)
- `dart format` (CLI)
- `serverpod create-migration` (when updating data models)
- Running tests: `dart test` in `res_q_sync_server/`
