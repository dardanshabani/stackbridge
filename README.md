# StackBridge

**Your next chapter starts here.** A learning-path workspace built in **Elixir and Phoenix LiveView** for Proxify's Go beyond your stack challenge (Far tier).

## Run locally

Requirements: **Elixir 1.18.4 or newer compatible 1.x, Erlang/OTP 27 or newer compatible with your Elixir build, Git**, and a modern browser. Tested on Windows with Elixir 1.18.4 / OTP 27.3. No PostgreSQL or Node installation is needed. The first setup needs internet access to Hex and GitHub. Official installation instructions: https://elixir-lang.org/install/.

From the repository root:

```sh
mix local.hex --force
mix local.rebar --force
mix setup
mix phx.server
```

On Windows use `mix.bat` if PowerShell reports a script execution-policy issue. Open **http://127.0.0.1:4000**. Each browser gets a signed profile identifier. Actual profiles live in the ignored `data/profiles.json`, survive restarts, and never enter Git. Keep the browser cookie to retain access. Use a private window for a fresh fictional profile.

A convenience Windows launcher is also available:

```powershell
./scripts/start.ps1
```

On the development workspace, this launcher can use the workspace-local runtime; a fresh clone requires Elixir/OTP on PATH. Run from an ordinary terminal. No administrator privileges are required. Phoenix may warn about Windows symlink support; the copied JS/CSS files work without symlinks.

## Enable the real AI coach

The planner and progress flow work without an API key. **Offline guide is deterministic and does not count as a live LLM demonstration.** Live mode calls OpenAI Chat Completions using `OPENAI_API_KEY` and optional `OPENAI_MODEL` (default `gpt-4.1-mini`). Use an account with access to the selected model and available API credit.

For Windows, stop an existing server first, then use the hidden prompt:

```powershell
./scripts/start.ps1 -WithAI
```

For macOS/Linux, avoid placing the key in shell history:

```sh
read -rs -p 'OpenAI API key: ' OPENAI_API_KEY; echo
export OPENAI_API_KEY
mix phx.server
```

Do not write a key into source, notes, logs, or an environment file. Secrets are read at runtime and are not stored by the application. Live requests send the goal, skill levels/experience years, current path, weekly availability, and coach message to OpenAI; display name and background text are excluded. Advice stays in the LiveView process; only explicitly applied skill IDs enter the saved plan.

Choose **Live AI coach**, enter a practical request, and click **Find my next move**. The response provides personalized advice and an exercise with acceptance criteria. Suggested catalog additions require **Apply suggested skills**. Unknown IDs, malformed/oversized output, provider errors, and timeouts fall back without changing the plan. Responses to an outdated profile are discarded. Choose **Simulate provider failure** to demonstrate graceful recovery without a paid call.

## Five core capabilities

| Capability | Where to demonstrate it |
|---|---|
| Skill profile | Save a display name, background, goal, hours/week, skill levels, and experience years in Skill profile. |
| Gap analysis | Inspect missing working-level skills in Gap analysis; add catalog/custom skills or exclude skills. |
| Learning path | Follow prerequisite-ordered steps with tasks, acceptance criteria, references where curated, and time estimates. |
| Progress check | Save evidence to complete the next step; see what comes next. Change goals and see added/removed counts and preserved completion. |
| Agent feature | Ask the live coach to adapt practice to your situation; review/apply validated suggestions, then demonstrate failure recovery. |

The original `skills.json` is copied unchanged from the [Proxify starter](https://github.com/proxify-hackathons/go-beyond-your-stack-starter). Taxonomy parents are treated as prerequisites. Explicitly labeled StackBridge extensions supply missing functional programming, Elixir, OTP, ExUnit, Phoenix, LiveView, Ecto, and release nodes. Custom skills have no inferred prerequisites. Proficiency 2 (Working) satisfies a skill; Exploring needs two practice hours rather than four. These are simple estimates. Completion records evidence and a timestamp and is self-assessed, not independently verified. Known skills can remove steps; evidence remains saved if a step returns later.

## Verify

```sh
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

Tests cover prerequisite traversal, duplicate roots, known skills, custom gaps, evidence validation, progress preservation, durable storage/restart, write failure, provider output validation/failure, and LiveView interactions. CI repeats checks on Linux. See [validation](docs/VALIDATION.md) for what has actually been run.

## Optional Docker setup

A Dockerfile is provided; **the container path has not been run locally because Docker Desktop is not running**. With Docker Engine available:

```sh
docker build -t stackbridge .
export SECRET_KEY_BASE="$(openssl rand -base64 64)"
docker run --rm -p 127.0.0.1:4000:4000 -v stackbridge-data:/app/data -e SECRET_KEY_BASE -e OPENAI_API_KEY -e OPENAI_MODEL stackbridge
```

The named volume preserves profiles. For an offline run omit the OpenAI variables. In PowerShell, generate a secret without printing it using `$env:SECRET_KEY_BASE = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(64))`, then pass `-e SECRET_KEY_BASE`. `PHX_HOST` defaults to localhost in the image. A remote deployment requires its own hostname, persistent storage, and TLS proxy configuration.

## Architecture and limits

Pure `Planner` functions derive plans; `Catalog` owns the graph; a supervised `Store` serializes durable JSON writes; `Coach` validates bounded provider suggestions; LiveView owns interactive state and asynchronous calls. Browser clients are copied from locked Hex dependencies by `mix assets.setup`; no JavaScript build tool is needed. Typography uses Google Fonts with system-font fallback.

This is a local, single-node demo. No authentication, account recovery, multi-node storage, or concurrent-tab conflict resolution is included. Do not expose it as a public multi-user service. A corrupt persistence file stops startup rather than silently discarding profiles; restore a backup or move the file aside to start fresh. Keep personal/client information out of demo profiles. Development/test signing values generated by Phoenix are non-production placeholders; production requires `SECRET_KEY_BASE` at runtime.

## Submission materials

- [Decision log](.worklog/README.md): decisions recorded alongside implementation; commit trailers link the history. Do not squash, rebase, or force-push.
- [Agent guidance](AGENTS.md) and [sanitized work record](.worklog/AGENT_SESSIONS.md): the latter is a curated summary, not a raw session export.
- [Three-minute demo script](docs/DEMO.md), [submission draft](docs/SUBMISSION.md), and [Elixir walkthrough](docs/ELIXIR_GUIDE.md).
- [Original challenge requirements](docs/CHALLENGE.md) and `STACK_TIERS.md` retained for traceability.

The public repository is [dardanshabani/stackbridge](https://github.com/dardanshabani/stackbridge). Preserve its history, record and host the demo, and submit the repository/video links through your challenge dashboard by **December 9, 2026, 09:00 CET**. A real live AI call was verified on December 8; the final hosted screen recording is still required. See [API setup](docs/API_SETUP.md) for key input options.
