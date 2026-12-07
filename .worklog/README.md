# Work log

Decisions are recorded with implementation and linked through `Decision: Dn` commit trailers. Keep this file under 200 lines; preserve history.

## About your build

| | |
|---|---|
| Stack you built in | Elixir 1.18 / OTP 27, Phoenix LiveView |
| Interface | Browser UI |
| Coding agent(s) and model(s) | Codex (model identifier not exposed to this session) |
| LLM used in the agent feature | Configurable OpenAI chat model; offline fallback is explicitly labeled |
| Extensions built | Prerequisite ordering, evidence notes, review-before-apply coaching |

## Decisions

### D1. One Elixir application with LiveView
- **When:** day 4, December 7
- **Area:** architecture and tooling
- **Context:** Build all five capabilities in an assigned Far stack with limited time.
- **Options considered:** Rust with a separate frontend; Elixir/Phoenix LiveView.
- **Choice:** Elixir with LiveView and ordinary CSS; no Node build step.
- **Why:** One language owns interaction and domain logic; accepts server-connected UI as a trade-off.
- **Agent's role:** Agent inspected the starter and local tools, proposed Elixir; participant approved the stack and implementation.
- **Commits:** See `git log --grep="Decision: D1" --oneline`.
- **Looking back:** Review after the working demo.

### D2. Pure graph planner with local durable storage
- **When:** day 4, December 7
- **Area:** data and planning
- **Context:** Need repeatable gap analysis, prerequisite steps, and progress that survives goal changes.
- **Options considered:** Let the model own the plan; graph-derived plan with optional coaching.
- **Choice:** Pure planner, unchanged starter graph plus explicit extensions, supervised local storage.
- **Why:** Predictable behavior during provider failure; no database installation. This is a local demo, not a multi-node production service.
- **Agent's role:** Agent identified missing Elixir taxonomy nodes and designed stable skill IDs to preserve progress.
- **Commits:** See `git log --grep="Decision: D2" --oneline`.
- **Looking back:** Review after persistence and replanning tests.
