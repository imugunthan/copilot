---
name: vitest-rtl-cases
description: Use when writing frontend unit and component tests from a task bundle.
---
# Frontend test cases

```tsx
// src/features/questions/questions.test.tsx
describe('Defer question', () => {
  describe('positive', () => {
    it('defers with a reason and shows the Deferred tag', async () => {
      server.use(http.post('*/questions/:id/defer', () => HttpResponse.json(deferredQuestion)));
      renderWithProviders(<SourcesRoute />, { route: '/p/p1/sources' });
      await user.click(await screen.findByRole('button', { name: /defer q-04/i }));
      await user.type(screen.getByLabelText(/reason/i), 'Client to confirm');
      await user.click(screen.getByRole('button', { name: /^defer$/i }));
      expect(await screen.findByText(/deferred/i)).toBeInTheDocument();
    });
  });
  describe('negative', () => {
    it('keeps the dialog open and shows the field error on 422', async () => { /* … */ });
  });
  describe('affected', () => {
    it('refreshes the open-items count on Overview', async () => { /* … */ });
  });
});
```

## Rules

- Query by role and accessible name, never by class or test id unless there is no role.
- MSW handlers are generated from `api/openapi.yaml` examples in `src/test/handlers.ts`; override per test.
- `renderWithProviders` gives a fresh QueryClient, router and theme per test.
- Each component test file has `positive`, `negative` and `affected` blocks matching the bundle.
- Coverage on changed files ≥ 80% (`vitest --coverage`).
