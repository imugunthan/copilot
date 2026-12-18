# Engineering Co-Pilot · Frontend state management

Artifact 14 of 17 · frontend · Dec 18, 2026

State lives in exactly one of four places. **Server data** lives in the TanStack Query cache. **Shareable view state** lives in the URL. **Local UI state** lives in small Zustand stores. **Form drafts** live in react-hook-form. Nothing is copied between them.

## Where each kind of state lives

| Kind | Store | Examples | Lifetime |
| --- | --- | --- | --- |
| Server data | TanStack Query | projects, questions, documents, versions, artifacts, tasks, change requests | Cached; refreshed by invalidation, SSE events and focus |
| View state to share or reload | URL search params (typed) | PD tab, open task, compare base, artifact view, task grouping, trace filter | The URL |
| UI-only state | Zustand | theme, side-nav collapsed, chat drawer open and draft reply, toasts | Session (theme persisted) |
| Form state | react-hook-form + Zod | new project, defer reason, change request, provider key, skill editor | Until submit or close |
| Streaming draft | Component state | the assistant message being streamed | Until the `done` event |

## Query keys

```ts
// src/api/keys.ts
export const qk = {
  authSession: () => ['auth-session'] as const,
  projects: (stage?: string) => ['projects', { stage }] as const,
  overview: (projectId: string) => ['project', projectId, 'overview'] as const,
  sources: (projectId: string) => ['project', projectId, 'sources'] as const,
  questions: (projectId: string, status?: string) => ['project', projectId, 'questions', { status }] as const,
  chatSession: (sessionId: string) => ['chat-session', sessionId] as const,
  decisions: (sessionId: string) => ['chat-session', sessionId, 'decisions'] as const,
  documents: (projectId: string) => ['project', projectId, 'documents'] as const,
  versions: (documentId: string) => ['document', documentId, 'versions'] as const,
  version: (versionId: string) => ['version', versionId] as const,
  compare: (versionId: string, baseId: string) => ['version', versionId, 'compare', baseId] as const,
  specPack: (projectId: string) => ['project', projectId, 'spec-pack'] as const,
  artifacts: (projectId: string) => ['project', projectId, 'artifacts'] as const,
  taskGroups: (projectId: string, group: string) => ['project', projectId, 'tasks', { group }] as const,
  task: (taskId: string) => ['task', taskId] as const,
  changeRequests: (projectId: string) => ['project', projectId, 'change-requests'] as const,
  trace: (projectId: string, filter: string) => ['project', projectId, 'trace', { filter }] as const,
  job: (jobId: string) => ['job', jobId] as const,
};
```

Keys start with the scope and the project ID, so `invalidateQueries({ queryKey: ['project', id] })` refreshes a whole project after a change request is applied.

## Cache settings

| Data | `staleTime` | Notes |
| --- | --- | --- |
| Session | 5 min | Refetched after refresh-token rotation |
| Lists (projects, questions, tasks, change requests) | 30 s | Plus invalidation on every mutation |
| Immutable versions (document, artifact, skill) | Infinity | Never change once written |
| Overview, Spec Pack, artifacts status | 15 s | Also updated by job events |
| Usage and audit | 5 min | Admin screens |

## Invalidation map (affected flows)

| After this change | Invalidate |
| --- | --- |
| Answer or defer a question | questions, overview |
| Remove a source | sources, questions, documents, overview, trace |
| Decision updated | decisions, specPack |
| Version approved | versions, documents, overview, specPack |
| Artifacts generated (job done) | artifacts, overview |
| Tasks sent | taskGroups, overview |
| Agent reports a task Implemented (via job or poll) | taskGroups, task, trace |
| Change request approved | the whole project (`['project', id]`) |
| Provider key or model settings saved | llm providers, settings |

## Live updates

- Chat: SSE `token` events build the draft in component state; `decision` events invalidate decisions; `done` writes the final turn into the session query with `setQueryData`.
- Jobs: `useJobProgress(jobId)` subscribes to `/jobs/{id}/stream`; on `done` it invalidates the keys the job kind affects (table above).
- Window focus refetches stale lists, so another user's changes appear without a reload.

## Zustand stores

```ts
// src/stores/ui.ts
type UiState = {
  theme: 'dark' | 'light';
  navCollapsed: boolean;
  drawer: { kind: 'chat'; sessionId: string } | null;
  setTheme: (t: UiState['theme']) => void;
  toggleNav: () => void;
  openDrawer: (d: NonNullable<UiState['drawer']>) => void;
  closeDrawer: () => void;
};
export const useUi = create<UiState>()(persist((set) => ({ /* … */ }), { name: 'copilot-ui', partialize: (s) => ({ theme: s.theme, navCollapsed: s.navCollapsed }) }));
```

`src/stores/toasts.ts` is the only other store. Server data, IDs of selected items and tabs never go into Zustand.

## Optimistic updates

Used only where the server rarely refuses and the result is visible at once: answering a question and toggling data-handling switches. Each optimistic update rolls back on error and shows the problem's title in a toast. Approvals, sends and change-request decisions wait for the server.
