# Engineering Co-Pilot · Frontend router design

Artifact 13 of 17 · frontend · Dec 18, 2026

The web app has 17 routes for the 13 prototype screens, plus sign-in, the full-screen document viewer and error pages. It uses TanStack Router with file-based routes, typed path and search parameters, and route loaders that prefetch with TanStack Query. Every route is code-split. Guards run in `beforeLoad`, so an unauthorised screen never renders.

## Route tree

```mermaid
flowchart LR
  R["__root<br/>shell, toasts"] --> SI["/sign-in"]
  R --> CB["/auth/callback"]
  R --> W["/w/$workspaceSlug<br/>guard: signed in, member"]
  W --> PR["/projects"]
  W --> P["/p/$projectId<br/>guard: project member"]
  P --> OV["/ (Overview)"]
  P --> SO["/sources"]
  P --> PD["/pd"]
  PD --> RQ["/pd/requirements/$code"]
  P --> UX["/prototype"]
  P --> SP["/spec-pack"]
  SP --> DV["/spec-pack/$docType/r/$rev"]
  P --> AR["/artifacts/$kind"]
  P --> TK["/tasks"]
  P --> CR["/change-requests/$code"]
  P --> TR["/trace"]
  W --> AD["/admin<br/>guard: workspace admin"]
  AD --> LP["/llm-providers"]
  AD --> SK["/skills/$skillId"]
```

## Routes

| Route | Screen (board) | Search params (typed with Zod) | Loader prefetches | Guard |
| --- | --- | --- | --- | --- |
| `/sign-in` | Sign-in | `redirect?` | n/a | Signed out only |
| `/auth/callback` | OIDC return | `code`, `state`, `idp` | Session | Public |
| `/w/$ws/projects` | Projects (01) | `stage?` | projects, review items | Member |
| `/w/$ws/p/$projectId` | Overview (02) | n/a | overview | Project member |
| `…/sources` | Sources (03) | `q?` (question code to open), `chat?` (`answer-all`) | sources, questions | Project member |
| `…/pd` | Product definition (04) | `tab` = `human` \| `ai` \| `register` | documents, current versions, requirements page 1 | Project member |
| `…/pd/requirements/$code` | Requirement detail (05) | n/a | requirement, trace | Project member |
| `…/prototype` | UX Prototype (06) | `width` = `desktop` \| `tablet` \| `phone`, `full?` | prototype | Project member |
| `…/spec-pack` | Engineering Spec Pack (07) | `session?` (document type of the open drawer) | spec pack, decisions | Project member |
| `…/spec-pack/$docType/r/$rev` | Document viewer (07, full screen) | `base?` (compare with), `view` = `preview` \| `markdown` | version, version list, compare when `base` | Project member |
| `…/artifacts/$kind` | Engineering artifacts (08) | `view` = `rendered` \| `source`, `table?` | artifacts, current version of `$kind` | Project member |
| `…/tasks` | Tasks (08b) | `group` = `module` \| `feature`, `task?`, `flow` = `positive` \| `negative` \| `affected` | task groups, selected task | Project member |
| `…/change-requests/$code?` | Change requests (09) | `status?` | list, selected request, impact | Project member |
| `…/trace` | Traceability (10) | `filter` = `all` \| `gaps` \| `impacted`, `module?` | trace page 1 | Project member |
| `/w/$ws/admin/llm-providers` | LLM providers (11) | n/a | providers, settings, usage | Workspace admin |
| `/w/$ws/admin/skills/$skillId?` | Skills (12) | `version?` | skills, selected skill | Workspace admin |
| `*` | Not found | n/a | n/a | n/a |

Every UI state that someone may want to share or reload lives in the URL: tabs, the open task, the compare base, the open session drawer. Opening a link restores the same view.

## Guards

```ts
// src/routes/w.$workspaceSlug/route.tsx
export const Route = createFileRoute('/w/$workspaceSlug')({
  beforeLoad: async ({ context, params, location }) => {
    const session = await context.queryClient.ensureQueryData(authSessionQuery());
    if (!session) throw redirect({ to: '/sign-in', search: { redirect: location.href } });
    const membership = session.memberships.find((m) => m.workspaceSlug === params.workspaceSlug);
    if (!membership) throw notFound();                  // never reveal other workspaces
    return { session, membership };
  },
});

// src/routes/w.$workspaceSlug/admin/route.tsx
export const Route = createFileRoute('/w/$workspaceSlug/admin')({
  beforeLoad: ({ context }) => {
    if (context.membership.role !== 'admin') throw notFound();
  },
});
```

Project routes check membership from `GET /projects/{projectId}`; a 404 from the API renders the Not found page. Role-specific actions inside a screen (Approve, Start session) are hidden or disabled from the project role in the loader context; the API enforces them again.

## Loaders and code splitting

```ts
// src/routes/w.$workspaceSlug/p.$projectId/tasks.tsx
const search = z.object({
  group: z.enum(['module', 'feature']).default('module'),
  task: z.string().optional(),
  flow: z.enum(['positive', 'negative', 'affected']).default('positive'),
});

export const Route = createFileRoute('/w/$workspaceSlug/p/$projectId/tasks')({
  validateSearch: search,
  loaderDeps: ({ search }) => ({ group: search.group, task: search.task }),
  loader: ({ context: { queryClient }, params, deps }) =>
    Promise.all([
      queryClient.ensureQueryData(taskGroupsQuery(params.projectId, deps.group)),
      deps.task ? queryClient.ensureQueryData(taskQuery(deps.task)) : undefined,
    ]),
  pendingComponent: TasksSkeleton,
  errorComponent: RouteError,
  component: TasksScreen,
});
```

- `autoCodeSplitting: true` in the router plugin: each route's component loads on first visit.
- Hovering a side-navigation link preloads its route and data (`defaultPreload: 'intent'`).
- `pendingComponent` is the skeleton of the final layout; `errorComponent` shows the problem title and Retry.

## Navigation shell

- `__root` renders SideNav (Workspace, the current project, Administration) and TopBar (search, project switcher, filters, theme).
- The project switcher keeps the current sub-route when it changes project (Tasks stays on Tasks).
- Badges in the side navigation (12 to review, 3 change requests) come from the overview query and refresh on its invalidation.
- The document viewer is a full-screen route, not a modal, so Back closes it and the URL can be shared.
