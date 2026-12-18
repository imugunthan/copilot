---
name: react-feature-module
description: Use when adding a screen or feature in apps/web/src/features.
---
# Feature module

```text
src/features/questions/
  api.ts               query keys and hooks (see tanstack-query-hooks)
  QuestionList.tsx     presentational, props in, events out
  QuestionRow.tsx
  DeferDialog.tsx
  useAnswerFlow.ts     feature logic (state machine for the chat drawer)
  questions.test.tsx   component tests (positive, negative, affected)
  index.ts             the only file other features may import
```

## Rules

- A route file (`src/routes/...`) loads data and lays out the screen; features render it. No fetching inside presentational components.
- Import across features only through `index.ts`; ESLint `no-restricted-imports` enforces it.
- Use Midnight components for every standard control (Button, Card, DataTable, Tabs, SegmentedControl, Dialog, Toast). Build new ones only when the UX references list them, under `src/components/`.
- Styles: Midnight tokens through CSS variables only; no hex colours, no pixel values outside the spacing scale.
- Every data view has loading (skeleton), empty, error (with Retry) and stale states.
- Disabled actions show why next to the control, not only in a tooltip.
- Text for status is never colour-only; include text for screen readers.
