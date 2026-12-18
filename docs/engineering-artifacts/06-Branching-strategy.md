# Engineering Co-Pilot · Branching strategy

Artifact 06 of 17 · shared by backend and frontend · Dec 18, 2026

Short-lived task branches merge into `develop`; tags on `develop` and `main` drive releases. One task, one branch, one PR. Backend and frontend follow the same flow in the same repository.

## Branches

| Branch | Purpose | Deploys to | Who merges |
| --- | --- | --- | --- |
| `main` | What is in production | production, on a `v*` tag with manual approval | Tech lead, from a release PR |
| `develop` | Integration branch; always green | dev, on every merge | Module owner after review |
| `task/<TASK-ID>-<slug>` | One task from the Co-Pilot, by an engineer or a coding agent | PR preview (frontend) | n/a |
| `fix/<issue>-<slug>` | A bug fix not tied to a task | PR preview | n/a |
| `release/<x.y>` | Stabilise a release; only fixes | staging, on an `rc-*` tag | Tech lead |
| `hotfix/<x.y.z>` | Urgent production fix from `main` | staging, then production | Tech lead |

`develop` and `main` are protected: no direct pushes, linear history (squash merge), required checks green, one approving review (two for paths owned by the tech lead in CODEOWNERS).

## Flow

```mermaid
gitGraph
  commit id: "v0.9.0" tag: "v0.9.0"
  branch develop
  checkout develop
  commit id: "develop"
  branch task/TASK-211
  checkout task/TASK-211
  commit id: "tests first"
  commit id: "implement"
  checkout develop
  merge task/TASK-211 id: "squash TASK-211"
  branch release/1.0
  checkout release/1.0
  commit id: "fix" tag: "rc-1.0.0-1"
  checkout main
  merge release/1.0 tag: "v1.0.0"
  checkout develop
  merge main id: "back-merge"
```

1. Create `task/<TASK-ID>-<slug>` from `develop` (the task bundle names it).
2. Commit with Conventional Commits and the task ID: `feat(sources): defer an open question [TASK-034]`. Types: feat, fix, refactor, test, docs, chore, build, ci, perf.
3. Open a PR early as a draft; mark it ready when the local gate passes.
4. Squash-merge into `develop`; the squash message keeps the Conventional Commit and the task ID. The branch is deleted.
5. Release: cut `release/x.y` from `develop`, tag `rc-x.y.z-n` for staging, fix on the branch only, then merge to `main` and tag `vx.y.z`. Merge `main` back into `develop`.
6. Hotfix: branch `hotfix/x.y.z` from `main`, tag, merge to `main` and back into `develop`.

## Pull request rules

| Rule | Backend | Frontend |
| --- | --- | --- |
| Size | Under 400 changed lines, excluding generated files and fixtures | Same |
| Required checks | backend: lint, unit, migrations, contract, security; integration when touching APIs | frontend: checks, unit, build, security; e2e when touching routes |
| Contract changes | `api/openapi.yaml` and the router in the same PR | Regenerated `schema.d.ts` in the same PR |
| Migrations | One Alembic revision per PR, with downgrade | n/a |
| Screenshots | n/a | Before and after at 1440 px for any visible change |
| Reviewers | Module owner; tech lead for security, migrations, gateway | Module owner; tech lead for routing, auth, sandbox |

PR template sections: what and why, task ID and requirements, tests added (positive, negative, affected flows), contract change (yes or no), migration (yes or no), screenshots, risks.

## Versioning

- The product uses semantic versions (`v1.4.0`); the API version is the path (`/v1`) and changes only for breaking changes.
- Release notes are generated from Conventional Commits between tags and grouped by module.
- Spec Pack revisions (r1, r2 …) are tracked in the product, not in Git branches. A release notes the Spec Pack revision it implements.
