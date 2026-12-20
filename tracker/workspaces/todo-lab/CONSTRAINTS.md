# Todo lab: constraints

- **todo_server** is a Dart HTTP server (`shelf`). It keeps todos in memory; no database yet. JSON over HTTP, on `localhost:8080`.
- **todo_app** is a Flutter app for Linux desktop. It talks to the server over HTTP only.
- Every change keeps both projects' analyzers clean and their tests passing, and adds tests for new behaviour.
- No new dependencies beyond the Dart and Flutter SDKs, `shelf`, `shelf_router` and `http` unless a story says why.
- Nothing is committed by agents.
