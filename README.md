# 🚨 ResQSync — Real-Time Critical Incident Dispatch Hub

**ResQSync** is a full-stack, sub-second emergency incident reporting and dispatch coordination system built with **Flutter Web**, **Serverpod (Dart)**, and **PostgreSQL (Neon Cloud)**. 

Originally built for the **Build Something Real: The Serverpod Hackathon**, ResQSync eliminates polling delays by utilizing Serverpod's persistent WebSocket streaming endpoints and pub/sub architecture to synchronize field reports with command center dispatchers in real time.

🔗 **Demo Video:** [Watch on YouTube](https://youtu.be/NYzIEH6RYaQ)

---

## 🏗️ System Architecture

```text
┌─────────────────────────┐         WebSockets (Pub/Sub)        ┌─────────────────────────┐
│   Field Reporter UI     │ ◄─────────────────────────────────► │    Serverpod Backend    │
│     (Flutter Web)       │         RPC / Streaming API         │     (Dart Monolith)     │
└─────────────────────────┘                                     └────────────┬────────────┘
                                                                             │
┌─────────────────────────┐         WebSockets (Pub/Sub)                     │ Serverpod ORM
│  Dispatcher Command UI  │ ◄─────────────────────────────────►              ▼
│     (Flutter Web)       │                                     ┌─────────────────────────┐
└─────────────────────────┘                                     │  PostgreSQL (Neon Cloud)│
                                                                └─────────────────────────┘
