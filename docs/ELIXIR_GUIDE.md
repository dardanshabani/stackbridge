# Explain the application confidently

## The five Elixir ideas in this project

1. **Immutable data:** Planner functions return a new profile or plan instead of changing an existing object. `Map.merge` creates the updated value.
2. **Pattern matching:** `{:ok, result}` and `{:error, reason}` make success and failure explicit. Completion accepts only the current next step.
3. **Pipelines:** `profile |> Planner.plan()` reads as “take the profile, then build its plan.”
4. **Processes and supervision:** Store is a GenServer that serializes access. Application starts it under a supervisor, alongside Phoenix's endpoint and PubSub.
5. **LiveView:** The server owns UI state. Browser events reach `handle_event`; updated assigns produce a small DOM patch over a WebSocket. `start_async` keeps the page responsive during coaching.

## Where to look

| Module | Responsibility |
|---|---|
| Catalog | Starter skill graph, extensions, goals, and practice tasks |
| Planner | Gap derivation, prerequisite order, estimates, completion, and replanning |
| Store | Durable JSON persistence with serialized atomic replacement |
| Coach | Bounded prompt context, provider request, response validation, and fallback |
| WorkspaceLive | Form validation, events, async coaching, and rendered state |

## Honest trade-offs

The app uses self-assessed evidence; it does not execute learner code or certify mastery. The graph's parent links approximate prerequisites. The local JSON store is appropriate for a single-node demo, but lacks database transactions across nodes, concurrent browser-edit conflict detection, account recovery, and synchronization. AI advice may be wrong; it cannot silently replace the path. Requests are bounded and not retried automatically to avoid duplicate cost. The offline guide is deterministic, not an LLM.
