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
- **Looking back:** The browser flow works with no Node or database install; the single-stack choice reduced setup.

### D2. Pure graph planner with local durable storage
- **When:** day 4, December 7
- **Area:** data and planning
- **Context:** Need repeatable gap analysis, prerequisite steps, and progress that survives goal changes.
- **Options considered:** Let the model own the plan; graph-derived plan with optional coaching.
- **Choice:** Pure planner, unchanged starter graph plus explicit extensions, supervised local storage.
- **Why:** Predictable behavior during provider failure; no database installation. This is a local demo, not a multi-node production service.
- **Agent's role:** Agent identified missing Elixir taxonomy nodes and designed stable skill IDs to preserve progress.
- **Commits:** See `git log --grep="Decision: D2" --oneline`.
- **Looking back:** Tests verify serialized writes, restart durability, graph ordering, and preserved completion. A shared deployment would need a database and authentication.

### D3. Bounded, asynchronous coach suggestions
- **When:** day 4, December 7
- **Area:** agent feature and failure recovery
- **Context:** AI should personalize exercises without corrupting the graph or blocking progress.
- **Options considered:** Free-form autonomous plan replacement; validated suggestions reviewed by the learner.
- **Choice:** An asynchronous OpenAI call returns advice, a next exercise, and at most five catalog skill IDs. Validate the shape and IDs; require an explicit apply action. Discard responses when the profile changes during the request.
- **Why:** The LLM adds contextual practice while the graph remains reliable. Offline, missing-key, malformed-output, and provider-failure states are clearly labeled.
- **Agent's role:** Agent implemented the adapter, validation, fallback, UI, and provider failure tests. Participant supplied additional judging-environment context.
- **Commits:** See `git log --grep="Decision: D3" --oneline`.
- **Looking back:** Offline and failure behavior work in the browser. A live paid-provider call is still pending a participant-supplied key.

### D4. Reproducible setup and evidence-led demo
- **When:** day 4, December 7
- **Area:** verification and delivery
- **Context:** Judges run on an isolated machine and need a short demo of all five capabilities.
- **Options considered:** Assume local tooling; document native setup and provide a container path.
- **Choice:** Lock dependencies, copy JS from installed Phoenix packages, include CI, clean setup instructions, and a timed demo script.
- **Why:** Avoids relying on the development machine. Container execution still needs separate verification because Docker is not running locally.
- **Agent's role:** Agent ran domain and LiveView tests and manually checked profile saving, completion, replanning, reload durability, and simulated provider failure in the browser.
- **Commits:** See `git log --grep="Decision: D4" --oneline`.
- **Looking back:** Record final test results in docs/VALIDATION.md. Do not present an untested live call or container run as verified.

## Anything else
### D9. Reset only the current browser's demo profile
- **When:** day 5, December 8
- **Area:** demo preparation
- **Context:** The participant requested a clean start and an exact coherent recording sequence.
- **Options considered:** Delete the entire profile data file; reset only the current browser through its LiveView session.
- **Choice:** Confirmed Reset demo action restores the default profile while leaving other browser profiles and server configuration intact.
- **Why:** Supports repeatable recording without restarting the key-enabled server or clearing unrelated profiles.
- **Agent's role:** Agent backed up local profile data, added reset/isolation/reload tests, reset the requested Chrome profile, and prepared exact dropdown choices and a PostgreSQL-focused AI prompt.
- **Commits:** See `git log --grep="Decision: D9" --oneline`.
- **Looking back:** Chrome now shows 0% and the default six-step path. All 27 tests pass.

### D8. Apply only new coach skills and keep the result visible
- **When:** day 5, December 8
- **Area:** AI review and feedback
- **Context:** Suggestions could name skills already in the path, causing zero additions and a confirmation above the viewport.
- **Options considered:** Keep duplicate suggestions; filter covered skills and show application feedback inline.
- **Choice:** Filter current-path, completed, and working-level skills before offering additions. Recheck on apply, avoid redundant revisions, preserve the advice, and show named additions plus the revision summary beside it.
- **Why:** Makes actual effects visible and explains when no changes are necessary.
- **Agent's role:** Agent added regression tests and verified a live PostgreSQL/Ecto suggestion was applied with the expected path nodes and inline feedback in a separate browser tab.
- **Commits:** See `git log --grep="Decision: D8" --oneline`.
- **Looking back:** Real browser verification showed PostgreSQL and Ecto added with their prerequisite. All 26 tests pass.

### D7. Make goal editing visibly navigate to the selector
- **When:** day 5, December 8
- **Area:** interaction
- **Context:** Edit your goal switched tabs below the banner without bringing the selector into view, making it appear unresponsive.
- **Options considered:** Leave navigation as a tab switch; scroll and focus the existing goal field.
- **Choice:** Dedicated edit-goal event opens the profile and dispatches a client event after the DOM patch to scroll and focus the selector.
- **Why:** Makes the expected next action visible without duplicating goal state in a modal.
- **Agent's role:** Agent reproduced tab behavior in a separate test tab, added a regression test, and verified focused selector visibility in the browser.
- **Commits:** See `git log --grep="Decision: D7" --oneline`.
- **Looking back:** Verified the selector is focused and visible. All 24 tests pass.

### D6. Match provider output to the application's validation schema
- **When:** day 5, December 8
- **Area:** AI reliability
- **Context:** After fixing key input, the live provider returned content that local validation rejected.
- **Options considered:** Loosen parsing to accept arbitrary objects; require the provider to follow the same schema.
- **Choice:** Strict JSON Schema with required string fields, bounded lengths, and a catalog-ID enum. Recognize truncation and refusal explicitly; increase the bounded completion budget.
- **Why:** Prevents shape drift and invented skill IDs without weakening validation or silently changing paths.
- **Agent's role:** Agent checked official Structured Outputs guidance, implemented the contract, and added regression tests for schema alignment, truncation, and refusal.
- **Commits:** See `git log --grep="Decision: D6" --oneline`.
- **Looking back:** Verified a real browser-to-provider response on December 8: personalized exercise, acceptance criteria, and valid skill additions. All 23 tests pass.

### D5. Safe, actionable provider failure categories
- **When:** day 5, December 8
- **Area:** AI diagnostics
- **Context:** A real demo request produced only a generic unavailable message, obscuring the next action.
- **Options considered:** Display raw provider errors; show a fixed allowlist of safe categories.
- **Choice:** Classify quota, authentication, model access, request rejection, rate limits, upstream HTTP errors, and connection/TLS failures without echoing provider details or credentials.
- **Why:** Learners can identify configuration issues while their plan remains unchanged and secrets stay out of error messages.
- **Agent's role:** Agent observed the failing live request, verified keyless HTTPS connectivity, added categories and regression tests. A successful authenticated call remains pending.
- **Commits:** See `git log --grep="Decision: D5" --oneline`.
- **Looking back:** Live diagnosis identified HTTP/1 invalid_header_value. Whitespace normalization and key-format validation now prevent malformed authorization headers. The loaded key still fails character validation; participant must re-enter a clean key. No key was read or displayed by the agent.

- Hours and proficiency are estimates and self-assessments, not proof of mastery.
- Starter parent relationships are treated as learning prerequisites; that is a deliberately simplified taxonomy model.
- Local demo only: no account recovery, cross-device sync, or concurrent-edit conflict resolution.
