@AGENTS.md

## Claude Code only

- `AGENTS.md` above is the source of the rules. Change a rule there, not here.
- **Skills** (`.claude/skills/`): `/feature`, `/spec`, `/bugfix`, `/test`, `/pr`, `/doc-check`.
- **Agents** (`.claude/agents/`): `project-manager-docs` writes specs; `backend-engineer` and `frontend-engineer` write code and its tests; `devops-security-engineer` covers Docker, CI and security.
- **Hooks** (`.claude/settings.json`): `check-branch.sh` blocks source edits on `master`, and a reminder fires when API resources, environment files or infrastructure files are edited.
- A high-risk change (see `AGENTS.md` → "Tier") gets `/code-review` medium on its range before the pull request.
