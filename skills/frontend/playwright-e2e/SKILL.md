---
name: playwright-e2e
description: Use for end-to-end journeys and accessibility checks against the docker compose stack.
---
# End-to-end tests

- One spec per journey in `apps/web/e2e/`: sources-to-pd, spec-pack-session, artifacts-to-tasks, change-request, admin-providers.
- Sign in through the magic link (read the email from Mailpit's API), then reuse `storageState`.
- The stack runs with `LLM_FAKE_PROVIDER=true`, so generated content is stable; assert on structure, not on wording.
- Every journey runs `checkA11y(page)` with axe on each screen it visits; any serious or critical violation fails.
- Use the uploaded test prototype `e2e/fixtures/prototype.html` to cover the sandbox frame; assert that it cannot read `document.cookie` from the app origin.
- Keep each spec under 60 seconds; mark long ones `test.slow()`.
