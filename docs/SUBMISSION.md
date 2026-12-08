# Submission draft

## Project name
StackBridge

## Short summary
A personalized bridge into a new stack: graph-based skill gaps, prerequisite learning paths, evidence-backed progress, and an AI coach that keeps working gracefully when the provider fails.

## Full description
StackBridge helps developers turn a role, project, or new-stack goal into manageable practice. Learners store their current skills, proficiency, years of experience, background, and weekly availability. The app combines Proxify's supplied skill taxonomy with clearly labeled Elixir-specific extensions to derive prerequisite-ordered learning paths.

Each step includes a practice task and observable completion criteria. Learners record evidence, see what comes next, add or remove skills, and change goals while keeping completed work. Profiles persist locally across reloads and application restarts.

An optional OpenAI-powered coach uses the current goal, skills, path, and request to suggest personalized exercises and useful catalog skills. Model output is validated and changes require learner review. Missing credentials, invalid responses, timeouts, and failures produce an explicitly labeled offline guide while preserving the saved plan.

Built in Elixir and Phoenix LiveView, with a pure planning context and a supervised durable local store. The repository includes tests, a decision log, agent guidance, setup instructions, and a timed demo script.

## Stack built in
Elixir / Phoenix LiveView (Far tier)

## Repository link
https://github.com/dardanshabani/stackbridge — published with the existing Git history.

## Demo video
Pending recording and upload. Must show all five core capabilities, including a real live-AI response and provider failure behavior.

## Before submitting
- Repository published; preserve the current unsquashed history.
- Real live-AI response verified on December 8 using the participant's environment-supplied key; include it in the final recording.
- Record and host the screen recording (maximum 3 minutes).
- Review agent records; this repo includes a sanitized work summary, not a raw Codex session export. Add a sanitized raw export if available.
- Fill in the repository and demo links, then submit from the dashboard before December 9, 2026, 09:00 CET.
