# Engineering Co-Pilot · Best practice guide · frontend

Artifact 07 of 17 (part B) · React 18, TypeScript, TanStack Router and Query, Midnight · Dec 18, 2026

These are the rules reviewers check in every frontend PR. ESLint, TypeScript, the API drift check, the bundle budget and the axe checks enforce most of them.

## Structure

1. **Routes load, features render.** Route files declare loaders and layout; feature components receive data by props. No `useEffect` fetching.
2. **Feature boundaries.** Import another feature only through its `index.ts` (`no-restricted-imports`).
3. **Generated API types.** Use `src/api/schema.d.ts` types; never hand-write a response type. `npm run check:api-drift` fails when the types are stale.
4. **Server state in the query cache, UI state in Zustand.** Never copy server data into a store (artifact 14).

## UI and design system

- Midnight components for every standard control; custom components only from the UX references list, built from tokens.
- Tokens only: no hex colours, no font sizes or spacing outside the scale. Both themes must look right; check light and dark before review.
- Match the prototype at 1440 px and keep layouts working down to 1280 px.
- Every data view handles loading (skeleton of the final layout), empty, error with Retry, and stale.
- Disabled actions explain themselves next to the control (for example, "3 artifacts missing").
- Long jobs never block the screen: live dot and progress on the item, toast with a link on completion.

## Accessibility (WCAG 2.2 AA)

- Semantic HTML first; ARIA only when no element fits.
- Every control has an accessible name; icons alone need `aria-label`.
- Status is never colour alone; status dots carry visually hidden text.
- Drawers and dialogs trap focus, close on Escape and return focus to the trigger.
- Keyboard access to the chat drawer, document viewer, version compare and task list.
- Playwright runs axe on every screen; serious or critical findings fail CI.

## Security

- Render Markdown with markdown-it and sanitise with DOMPurify; never `dangerouslySetInnerHTML` on unsanitised content.
- The prototype frame loads only `VITE_PROTOTYPE_ORIGIN` with `sandbox="allow-scripts allow-forms allow-popups allow-modals"`; never add `allow-same-origin`.
- No tokens in `localStorage`; auth is httpOnly cookies. The client adds `X-CSRF-Token` to writes.
- No secrets in `VITE_*` variables.
- Content Security Policy from `nginx.conf` / CloudFront; no inline scripts.

## Performance

- Every route is code-split (TanStack Router `autoCodeSplitting`).
- Mermaid and Shiki load only when a document or artifact needs them (dynamic import).
- Initial JavaScript under 350 KB gzip (CI bundle budget).
- Lists over 100 rows (requirement register, trace matrix, source chunks) are virtualised.
- Interaction to Next Paint under 200 ms on a mid-range laptop.

## TypeScript and code style

- `strict: true`, `noUncheckedIndexedAccess: true`, `exactOptionalPropertyTypes: true`.
- No `any`; use `unknown` and narrow. Zod for any data that does not come from the typed API (URL search params, local storage).
- Components are function components with named exports; one component per file; files `PascalCase.tsx`, hooks `useThing.ts`.
- ESLint: typescript-eslint strict, react-hooks; Prettier for formatting; zero warnings allowed.

## Testing

- Component tests with Testing Library: query by role and name; positive, negative and affected blocks per task.
- MSW handlers built from the OpenAPI examples; override per test.
- Coverage ≥ 80% on changed files.
- Playwright journeys for each main flow, with axe, against the docker compose stack.
