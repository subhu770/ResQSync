# 🚨 ResQSync — Real-Time Critical Incident Dispatch Hub

**ResQSync** is a full-stack, sub-second emergency incident reporting and dispatch coordination system built with **Flutter Web**, **Serverpod (Dart)**, and **PostgreSQL (Neon Cloud)**[span_0](start_span)[span_0](end_span)[span_1](start_span)[span_1](end_span)[span_2](start_span)[span_2](end_span). 

Originally built for the **Build Something Real: The Serverpod Hackathon**, ResQSync eliminates polling delays by utilizing Serverpod's persistent WebSocket streaming endpoints and pub/sub architecture to synchronize field reports with command center dispatchers in real time[span_3](start_span)[span_3](end_span)[span_4](start_span)[span_4](end_span)[span_5](start_span)[span_5](end_span)[span_6](start_span)[span_6](end_span).

🔗 **Demo Video:** [Watch on YouTube](https://youtu.be/NYzIEH6RYaQ)[span_7](start_span)[span_7](end_span)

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
