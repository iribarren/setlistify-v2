# Agent configuration streamline

**Objective:** move setlistify-v2 to the shared setup: `AGENTS.md` as the source of rules, the friends tier, skills in place of commands, and no agent state in the repository.

**Branch:** `chore/agent-config-streamline`, from `master`. Not pushed.

## Decisions (user, 2026-12-22)

- Tier: friends. Free, no revenue of any kind.
- Other coding agents are used as well, so `AGENTS.md` is the source and `CLAUDE.md` imports it.
- Agent memory is untracked in public repositories; real credentials found there get rotated.

## Tasks

- [x] T1 `CLAUDE.md` became `AGENTS.md` (197 lines) with a "Tier: friends" section and a "Checks" block, and without the tooling section that is now machine-wide. The new `CLAUDE.md` (9 lines) imports it. The READMEs that cited `CLAUDE.md` now cite `AGENTS.md`.
- [x] T2 Six commands became skills with the same names. `/pr` runs only when the user types it, and its template no longer adds an attribution line. `setup-claude` and `add-tool` belonged to the old installer and are gone, with its manifest.
- [x] T3 The four agents lost the memory instructions pasted into each (about 135 lines apiece).
- [x] T4 `.claude/settings.json`: 38 allow rules removed (no effect in bypass mode), the Stop hook removed, and the edit reminder replaced by `doc-guard.sh`, which speaks only for API resources, environment files, external-API code and infrastructure files.
- [x] T5 `.claude/agent-memory/` (47 files) untracked and ignored. Git removes the files from a checkout when this branch is merged into it; a copy is in `~/.claude/backups/pre-streamline-2026-12-22/setlistify-v2-agent-memory/`.

## Checks

- Secret scan of the 47 memory files for value-shaped strings next to credential words: 3 candidates, none a credential (an API path, an identifier and an environment variable name). Nothing to rotate from this scan.
- gitleaks ran in the pre-commit hook on each commit of this branch.
- `doc-guard.sh` with four sample paths: three reminders, one silent, as intended.
- Not run: the backend and frontend suites (no source file changed).

## Follow-ups, none started

- **CI has failed on `master` since 2026-08-27** (head `ff0e626`), in three jobs: `compose-build-and-healthy` (services never report healthy), `secret-scan` (the env-vars drift step) and `backend` (cache warm-up). It predates this branch.
- **`./scripts/check-env-vars-drift.sh` exits 1 locally** with `APP_GID`, `APP_UID`, `EACCES` and `HEAD`. The last two are not variables: the script reads every upper-case word in backticks as one. The first two live in the root `.env.example`, which it does not read.
- **No licence file** in a public repository.
- The memory files remain in the git history. The scan found no credential, so the history was left alone.
- `docs/external-apis.md` still lists the commercial-use conversation with setlist.fm as outstanding. It matters only if the tier changes.
- Specs and prompts in `docs/` still name `CLAUDE.md` and the agents. They are history and were left as written.
