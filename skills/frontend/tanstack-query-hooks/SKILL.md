---
name: tanstack-query-hooks
description: Use when the UI reads or writes API data: typed client, query keys, mutations and invalidation.
---
# Query hooks

```ts
// src/features/questions/api.ts
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '@/api/client';            // openapi-fetch client typed from schema.d.ts
import { qk } from '@/api/keys';

export const questionsQuery = (projectId: string, status?: 'open' | 'answered' | 'deferred') =>
  queryOptions({
    queryKey: qk.questions(projectId, status),
    queryFn: async () => (await api.GET('/projects/{projectId}/questions', {
      params: { path: { projectId }, query: { status } },
    })).data!,
    staleTime: 30_000,
  });

export function useDeferQuestion(projectId: string) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: async ({ id, reason }: { id: string; reason: string }) =>
      (await api.POST('/questions/{questionId}/defer', { params: { path: { questionId: id } }, body: { reason } })).data!,
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.questions(projectId) });
      qc.invalidateQueries({ queryKey: qk.overview(projectId) });   // affected flow
    },
  });
}
```

## Rules

- All keys come from `src/api/keys.ts`, shaped `[scope, projectId, ...]`, so a project's data can be invalidated together.
- Never `fetch` directly; the client adds the CSRF header and handles 401 by refreshing once.
- Invalidate every query the change affects (the task's `affects` list is the checklist).
- Server data lives in the query cache only; never copy it into Zustand.
- Problem responses become typed errors; show `title` and field errors from `errors[]` in forms.
