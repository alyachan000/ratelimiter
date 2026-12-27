# rate-limiter
A self-contained, per-player rate limiter requiring 0 external dependencies to set up.

## Pros & Cons

| ✅ Pros | ⚠️ Cons |
| :--- | :--- |
| **Simple to set up** — Single drag-and-drop module (~30 lines) using a clean closure factory. | **Manual cleanup required** — Doesn't auto-hook `PlayerRemoving`; you must call `clear(player)` yourself to avoid memory leaks. |
| **Zero external dependencies** — Completely self-contained with no Signal, Janitor, or package setup needed. | **Simple cooldown only** — Tracks one timestamp per action; no burst/token-bucket limits (e.g. *X calls per Y seconds*). |
| **Strictly typed (`--!strict`) & private state** — Exported `Limiter` type with full autocomplete; timestamps are safely encapsulated inside a closure. | **Boolean result only** — Does not return remaining cooldown time, fire events, or handle penalties automatically. |

```
[dependencies]
ratelimiter = "alyachan000/ratelimiter@1.0.0"
```