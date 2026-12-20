# Todo lab: goals

A test bed for workspace agents: a small todo list with a server and an app, used to check that stories are refined, planned and built well across two projects.

1. **A todo list that works end to end.** The app shows, adds, completes and deletes todos, and everything it shows comes from the server.
2. **The server is the source of truth.** The app keeps no data of its own beyond what it is showing.
3. **Clear failures.** When the server is down or a request fails, the app says so and lets the user try again; it never shows stale data as if it were current.
