---
name: bugfix
description: "Bug fix workflow: diagnose, bugfix branch, fix, test."
---
Start the bug fix workflow for: $ARGUMENTS

Follow the Mandatory Workflow for bug fixes in `AGENTS.md`:

1. Investigate and reproduce the bug described: $ARGUMENTS
2. Create a `bugfix/<name>` branch from `master` in the appropriate repo
3. Implement the fix
4. Test the fix to verify it resolves the issue

Start by investigating the bug now.
