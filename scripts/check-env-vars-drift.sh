#!/usr/bin/env bash
# Fails if a variable documented in docs/env-vars.md is missing from the corresponding
# .env.example (AC-4.5). Intentionally simple: a name-extraction diff, not a parser.
set -euo pipefail
export LC_ALL=C

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

ENV_VARS_DOC="docs/env-vars.md"
BACKEND_EXAMPLE="backend/.env.example"
FRONTEND_EXAMPLE="frontend/.env.example"
# The root file holds what compose itself reads (the container uid and gid), not the app.
ROOT_EXAMPLE=".env.example"

# Names documented in docs/env-vars.md: any ALL_CAPS_WITH_UNDERSCORES token wrapped in
# backticks inside the "## Variables" section onward.
# A variable is documented by a table row whose first cell holds its name in backticks (a cell
# may hold several). A name that only appears in prose, such as an error code or a git ref, is
# not a variable.
documented=$(
  sed -n '/^## Variables/,$p' "$ENV_VARS_DOC" \
    | awk -F'|' '/^\|/ { print $2 }' \
    | grep -oE '`[A-Z][A-Z0-9_]*`' \
    | tr -d '`' \
    | sort -u
)

# Names actually present in both .env.example files (left-hand side of NAME=..., ignore comments).
provided=$(
  grep -hE '^[A-Z][A-Z0-9_]*=' "$BACKEND_EXAMPLE" "$FRONTEND_EXAMPLE" "$ROOT_EXAMPLE" \
    | sed -E 's/=.*$//' \
    | sort -u
)

missing=$(comm -23 <(echo "$documented") <(echo "$provided"))

if [ -n "$missing" ]; then
  echo "The following variables are documented in $ENV_VARS_DOC but missing from" >&2
  echo "$BACKEND_EXAMPLE / $FRONTEND_EXAMPLE / $ROOT_EXAMPLE:" >&2
  echo "$missing" >&2
  exit 1
fi

# The dev stack and CI take the backend's whole environment from its example file, and dotenv is
# disabled, so a variable the configuration reads but the file does not define breaks the app at
# the first request. A reference through the `default:` processor is optional and is skipped.
referenced=$(
  {
    grep -rhoE "%env\\([a-z_:]*[A-Z][A-Z0-9_]*\\)%" backend/config backend/src --include='*.yaml' --include='*.php' \
      | grep -vE "\\(([a-z_]+:)*default:" \
      | sed -E 's/.*[(:]([A-Z][A-Z0-9_]*)\)%$/\1/'
    # Attribute form, as in #[Autowire(env: 'NAME')]. No match is fine.
    grep -rhoE "env: '[A-Z][A-Z0-9_]*'" backend/src --include='*.php' \
      | sed -E "s/env: '([A-Z][A-Z0-9_]*)'/\\1/" || true
  } | sort -u
)

backend_provided=$(grep -hE '^[A-Z][A-Z0-9_]*=' "$BACKEND_EXAMPLE" | sed -E 's/=.*$//' | sort -u)

unprovided=$(comm -23 <(echo "$referenced") <(echo "$backend_provided"))

if [ -n "$unprovided" ]; then
  echo "The backend reads these variables, but $BACKEND_EXAMPLE does not define them:" >&2
  echo "$unprovided" >&2
  exit 1
fi

echo "OK: every documented variable is in an example file, and every variable the backend reads is in $BACKEND_EXAMPLE."
