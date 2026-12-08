# Validation record — updated December 8, 2026

## Automated checks

Environment: Windows, Elixir 1.18.4, Erlang/OTP 27.3. Dependencies are pinned in mix.lock.

- `mix format --check-formatted`: passed after formatting the templates.
- `mix compile --warnings-as-errors`: passed.
- `mix test`: **27 tests, 0 failures** after AI diagnostics, structured-output, goal-navigation, suggested-skill application, and isolated demo-reset regression tests.
- Starter skills.json SHA-256 matches the original clone: `63BF13899B2DAC3EB9A2AD7E2C18282005BB51300B5804A92B3FD5966FB40044`.
- Git whitespace check: passed with Windows CRLF recognized.

The tests include planner ordering/deduplication, proficiency, custom gaps, completion validation, evidence surviving path changes, durable updates/restart, isolated profiles, write failure, bounded provider suggestions, malformed/hallucinated/oversized responses, exceptions/timeouts, explicit offline/failure labels, and LiveView form flows.

## Browser walkthrough

Checked in the in-app Chromium browser against the running local Phoenix server:

- Layout renders with stylesheet and Phoenix browser clients.
- Saved fictional profile and JavaScript skill, level, and experience years.
- Completed the first step with evidence; the next step became available.
- Changed to the LiveView dashboard goal; revision summary preserved the completed step.
- Gap analysis showed the original SQL node and labeled StackBridge extensions.
- Simulated provider failure displayed a clearly labeled offline guide; the path remained usable.
- Reload preserved profile, selected goal, and completed evidence.
- Edit your goal opens the profile, scrolls to the goal dropdown, and focuses it. Verified in a separate browser tab on December 8.
- A live PostgreSQL/Ecto coach suggestion was applied in a separate test tab. The path gained PostgreSQL, Ecto, and the missing SQL prerequisite, and inline feedback named the additions. Already-covered Elixir was labeled separately rather than offered as a new addition.

## Still to verify

- A real OpenAI API call was verified on December 8 through the browser against the participant's AI-enabled server. It returned personalized pattern-matching exercises, acceptance criteria, and catalog-valid skill suggestions with the explicit Live AI response label. The key was entered locally by the participant and was not read or displayed by the agent.
- Docker image: provided but not run; local Docker Engine is unavailable.
- Linux CI: workflow provided; results become available after publication/push.
- Narrow/mobile layout: CSS breakpoints included; not yet visually checked at a mobile viewport.
- Final hosted recording: participant must record, upload, and submit the link.
