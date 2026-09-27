# ResQSync 🚨 Real-Time Emergency Incident Dispatch Platform

[![Serverpod](https://img.shields.io/badge/Serverpod-4.0.3-blue.svg)](https://serverpod.dev)
[![Flutter](https://img.shields.io/badge/Flutter-3.44.6-02569B.svg)](https://flutter.dev)
[![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791.svg)](https://postgresql.org)
[![Neon](https://img.shields.io/badge/Serverless%20Postgres-Neon-00E599.svg)](https://neon.tech)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**ResQSync** is an enterprise-grade full-stack real-time emergency incident dispatch and management platform. It pairs a **Serverpod** Dart backend powered by PostgreSQL with a **Flutter** command-center dashboard and mobile reporter portal.

---

## 🏛 Architecture Overview

ResQSync is organized as a multi-package Dart & Flutter workspace:

```
ResQSync/
├── res_q_sync_server/              # Serverpod Dart Backend Server
│   ├── lib/
│   │   ├── server.dart             # Server bootstrapper & configuration
│   │   └── src/
│   │       ├── models/             # Entity schemas (.spy.yaml)
│   │       │   └── incident.spy.yaml
│   │       ├── endpoints/          # RPC & WebSocket Streaming Endpoints
│   │       │   └── incident_endpoint.dart
│   │       └── generated/          # Auto-generated server ORM code
│   ├── migrations/                 # PostgreSQL versioned migrations
│   └── test/integration/           # Serverpod integration test suite
│
├── res_q_sync_client/              # Auto-Generated Serverpod Client SDK
│   └── lib/src/protocol/           # Strongly-typed models & RPC client
│
└── res_q_sync_flutter/             # Flutter Frontend Application
    └── lib/
        ├── models/                 # Incident templates & simulated GPS presets
        ├── screens/
        │   ├── main_screen.dart    # App Shell with navigation & WebSocket status
        │   ├── dispatcher_dashboard_view.dart  # Real-time incident dispatch queue
        │   └── reporter_view.dart  # Emergency reporting form & GPS simulator
        ├── services/
        │   └── incident_service.dart # Reactive state & stream manager
        ├── theme/
        │   └── app_theme.dart      # Command-center themed design system
        └── widgets/                # Incident cards, status badges, dispatch dialog
```

---

## ⚡ Real-Time WebSocket Streaming

ResQSync leverages Serverpod's message central and WebSocket streaming architecture:

```mermaid
sequenceDiagram
    autonumber
    actor Reporter as Citizen / Reporter (Flutter)
    participant Server as Serverpod Server (`IncidentEndpoint`)
    participant DB as PostgreSQL Database (Neon)
    actor Dispatcher as Dispatcher Dashboard (Flutter)

    Dispatcher->>Server: watchIncidents() [WebSocket Stream Connected]
    Reporter->>Server: createIncident(Incident incident)
    Server->>DB: Incident.db.insertRow(session, incident)
    DB-->>Server: Inserted Incident with generated ID
    Server->>Server: session.messages.postMessage('incidents', incident)
    Server-->>Dispatcher: [WebSocket Stream Event] New Incident Broadcast
    Dispatcher->>Server: updateIncidentStatus(id, 'dispatched', 'Engine-4')
    Server->>DB: Incident.db.updateRow(session, incident)
    Server->>Server: session.messages.postMessage('incidents', updated)
    Server-->>Dispatcher: [WebSocket Stream Event] Status Updated Live
```

- **Instant Event Propagation**: When an emergency incident is reported, it is immediately persisted in PostgreSQL and broadcast to all connected dispatchers in real time over WebSockets.
- **State Synchronization**: Dispatch actions, responder unit assignments, and resolution updates stream instantly without manual polling or page reloads.

---

## 🗄 Core Data Model & Database Persistence

The core entity is defined in `res_q_sync_server/lib/src/models/incident.spy.yaml`:

```yaml
class: Incident
table: incident
fields:
  title: String
  description: String
  latitude: double
  longitude: double
  status: String        # 'pending', 'dispatched', 'resolved'
  priority: String      # 'low', 'medium', 'high'
  reportedAt: DateTime
  assignedResponder: String?
```

### Server Endpoints (`IncidentEndpoint`)
- `createIncident(Session session, Incident incident)`: Persists incident to PostgreSQL and broadcasts live update event.
- `getIncidents(Session session)`: Queries all active incidents ordered by `reportedAt` descending.
- `updateIncidentStatus(Session session, int id, String status, String responder)`: Updates state and assigned unit in PostgreSQL and notifies connected listeners via WebSocket stream.
- `watchIncidents(Session session)`: Real-time stream endpoint providing continuous live feeds to Flutter clients.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.22.0+)
- [Dart SDK](https://dart.dev/get-dart) (3.12.0+)
- [Serverpod CLI](https://docs.serverpod.dev):
  ```bash
  dart pub global activate serverpod_cli
  ```

### 1. Configure Passwords & Secrets
Create `res_q_sync_server/config/passwords.yaml` (kept outside Git):

```yaml
development:
  database: 'YOUR_POSTGRES_PASSWORD'
  redis: 'YOUR_REDIS_PASSWORD'
  serviceSecret: 'YOUR_SERVICE_SECRET'
```

### 2. Run Database Migrations
Apply migrations to your PostgreSQL database instance:

```bash
cd res_q_sync_server
dart bin/main.dart --apply-migrations
```

### 3. Start the Serverpod Backend
```bash
cd res_q_sync_server
dart bin/main.dart
# Or start with Serverpod dev tools and hot reload:
serverpod start
```
The server will start listening on:
- API Server: `http://localhost:8080/`
- Web / Insights Server: `http://localhost:8082/`

### 4. Launch the Flutter Application
```bash
cd res_q_sync_flutter
# Run on Chrome (Web):
flutter run -d chrome

# Or run natively on Windows / macOS / Linux / Mobile:
flutter run
```

### 5. Run Integration Tests
```bash
cd res_q_sync_server
dart test
```

---

## 📱 Features & UI Showcase

### Dispatcher Command Center
- **Real-Time Feed**: Live incident queue with animated WebSocket status indicator.
- **Queue Filters**: Filter by *All*, *Pending Dispatch*, *Dispatched / En Route*, or *Resolved*.
- **Live Search**: Instant multi-field text matching across incident title, description, and responder unit IDs.
- **Operational Metrics**: Real-time counter widgets tracking pending emergency count, active units, and high severity alerts.
- **1-Tap Dispatch Modal**: Quick-assign responder units (*e.g., Squad-1 Alpha, Engine-4 Fire & Rescue, Medic-08*) with instant state broadcast.
- **Resolve Action**: Quick 1-tap incident resolution.

### Emergency Incident Reporter
- **1-Tap Emergency Templates**: Pre-configured incident scenarios (*Structure Fire, Multi-Vehicle Collision, Cardiac Distress, HazMat Gas Leak*).
- **Simulated GPS Coordinates**: Preset locations (*Downtown Core, Harbor Logistics, Civic Metro, North Expressway*) and simulated real-time GPS location jitter.
- **Severity Selector**: High, Medium, and Low severity chips with validation.

---

## 📄 License
This project is open source and available under the [MIT License](LICENSE).
