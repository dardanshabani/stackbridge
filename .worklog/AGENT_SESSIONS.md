# Sanitized coding-agent work record

This is a curated summary, not a raw Codex session export. No raw session export has been added.

## December 7 — requirements and setup
- Participant supplied challenge announcements and dashboard screenshots confirming Far: Rust or Elixir.
- Agent read the public starter README, stack table, decision-log template, and skill graph.
- Participant confirmed no experience in either stack, accepted Elixir/Phoenix, and instructed the agent to proceed.
- Agent cloned the public starter and set up a workspace-local official Erlang/Elixir toolchain after finding no installed runtime.
- Architecture: LiveView UI, pure prerequisite planner, local persistence, optional LLM suggestions with validation and review.

No client code or client data is used. Example profiles are fictional.

## December 7 — implementation and validation
- Built graph-derived prerequisite paths, proficiency-based gaps, evidence completion, revision summaries, and durable browser-specific profiles.
- Implemented an asynchronous OpenAI coach with schema/ID validation, explicit user application, stale-profile response rejection, and labeled fallback modes.
- Created the LiveView interface and copied locked Phoenix browser libraries without a Node build.
- Ran ExUnit/LiveView tests: 18 passed. Fixed ambiguous test button selectors and normalized template formatting.
- Checked browser profile saving, step completion, goal changes, taxonomy labels, simulated provider failure, and reload durability.
- Added native/Docker setup, CI, submission draft, timed demo, and an Elixir explanation guide.
- Participant requested help creating API access. Agent supplied official billing/key guidance and a hidden key prompt; no live paid call has been made.
- Participant explicitly approved publishing the project and history to their public StackBridge repository. Local profiles and credentials are excluded.
- Published the repository with its original commits. During final review, fixed custom-gap restoration so restoring exclusions also restores custom skills, and extended the LiveView test to cover it.
- December 8: A live recording attempt demonstrated the main flows and fallback, but real AI verification failed. Safe diagnostics isolated Req.HTTPError / HTTP1 invalid_header_value. Added whitespace normalization and key-format rejection; the participant must provide a clean key locally. No credential contents were inspected, logged, or committed.
- December 8: The participant reported only one masked character when pasting into Read-Host. Added a user-run clipboard input option to avoid console paste-control handling. The agent did not read the clipboard or execute the option with a real key.
- December 8: Key input succeeded and the provider returned content, but local validation rejected it. Replaced JSON mode with a strict response schema matching local string/length/skill-ID constraints; added explicit truncation/refusal handling. The AI-enabled server was stopped during verification.
- December 8: After the participant restarted the server, verified a real AI response in the browser. It supplied a personalized pattern-matching exercise with measurable criteria and valid catalog additions. No fallback or mock response was used for this verification. The participant's Chrome demo remains to be re-recorded with the corrected live feature.
