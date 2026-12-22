#!/bin/sh
# Hook: PostToolUse (Edit|Write). Prints one reminder when an edited file carries a documentation
# duty. Prints nothing for any other file.
f=$(sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
say() {
  printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"[doc-guard] %s"}}\n' "$1"
}
case "$f" in
  */backend/src/ApiResource/*|*/backend/src/Entity/*|*/backend/src/State/*|*/backend/src/OpenApi/*)
    say "API code edited: the OpenAPI document is the source of truth. Regenerate the client (cd frontend && npm run generate:api) before editing client code." ;;
  */.env.example|*/.env.dist)
    say "Environment file edited: docs/env-vars.md must match (./scripts/check-env-vars-drift.sh)." ;;
  */backend/src/Service/Setlist/*|*/backend/src/Service/Streaming/*)
    say "External API code edited: if behaviour, quota use or terms changed, update docs/external-apis.md." ;;
  *compose*.yaml|*compose*.yml|*/docker/*|*Dockerfile*)
    say "Infrastructure file edited: check README.md and docs/architecture.md." ;;
esac
exit 0
