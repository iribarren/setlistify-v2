# CI red on master

**Objective:** make the CI workflow pass again. It has failed on `master` since 2026-08-27; the last green run was on 2026-08-21.

**Branch:** `bugfix/ci-red-on-master`, from `master`.

## Causes found (run 51190003436, 2026-12-22)

- **backend / cache warm-up:** `Environment variable not found: "SETLISTFM_RATE_PER_SECOND"`. The job lists its environment by hand (22 variables); the backend now reads about 35 more, added by later features. Dotenv is disabled, so nothing fills the gap.
- **compose-build-and-healthy:** the stack mounts `./backend` over `/app`, so the image's `vendor/` is hidden and nothing installs it: the worker dies with "Dependencies are missing" and the backend cannot answer `/api/health`. The wait loop also counts a service without a healthcheck (the worker) as never healthy, and counts "unhealthy" as healthy.
- **secret-scan / env-vars drift:** the script reads every upper-case word in backticks as a variable (`EACCES`, `HEAD`) and ignores the root `.env.example`, where `APP_UID` and `APP_GID` belong.

## Tasks

- [x] T1 Drift script: a variable is a name in the first cell of a table row, and the root `.env.example` is read too. The rule still reads 68 of the 70 names the old one did; the two it drops are `EACCES` and `HEAD`.
- [x] T2 backend job: the environment comes from `backend/.env.example`, parsed by compose; the job's own `env` block wins for what differs on the runner.
- [x] T3 compose job: build with the runner's uid, install dependencies before the stack starts, `docker compose up --wait`, then check that no container restarted.
- [x] T4 What four months of red CI hid, found by running each CI step locally:
  - CS-Fixer: 15 files, fixed with `composer cs-fixer:fix`.
  - PHPStan (level 9, `src` and `tests`): 64 errors in five test files, then 6 more in four source files once CS-Fixer had turned their `/** @var */` docblocks into comments. All 70 fixed with types only.
  - ESLint: `jest` undefined in `frontend/jest.setup.js`; the global is now declared for that file.
  - Jest: `useReviewPromptCard.test.tsx` used the fixed date 2026-08-20 against a 30-day window, so it failed from late September on. The date is now relative to today.
  - `composer test` could not pass in the dev container: the suite peaks at 165 MB and PHP's limit there is 128 MB. The script now runs PHPUnit with 512 MB.
- [ ] T5 CI green on GitHub.

## Checks (local, 2026-12-23)

- `./scripts/check-env-vars-drift.sh`: OK, exit 0.
- `docker compose exec -T backend composer lint`: CS-Fixer 0 of 539 files, PHPStan no errors, exit 0.
- `docker compose exec -T backend php -d memory_limit=1G vendor/bin/phpunit`: 564 tests, 1 skipped, OK.
- `npx eslint .` in `frontend/`: 0 errors, 38 warnings.
- `npm run typecheck`: exit 0.
- `npm run generate:api` after a fresh OpenAPI export: no diff in `frontend/api/`.
- Jest, full run before the fixes: 408 of 413 passed. The four `useReviewPromptCard` failures pass after the fix. `SetlistRefreshAction.test.tsx` failed once in the full run and passed alone: possibly flaky under load.

## Open

- `SetlistRefreshAction.test.tsx` may be flaky.
- 38 ESLint warnings, mostly import order in tests.
