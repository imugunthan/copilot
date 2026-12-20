#!/usr/bin/env python3
"""Plan validation and task status tracking for the Engineering Co-Pilot build.

Commands (run from the repository root; plan files live in ./plan unless --plan is given):
  validate                      check every task file and coverage against plan/inventory.json
  init                          create plan/task-status.json from the task files (refuses if it exists)
  sync                          add new tasks, update titles/deps, keep existing statuses
  next [--agent NAME]           print the task to work on next
  start ID [--agent NAME]       mark a task in_progress
  done ID --tests-passed N --tests-failed 0 [--commit SHA] [--pr URL] [--note TEXT]
  block ID --reason TEXT        mark a task blocked with the question or missing input
  unblock ID [--note TEXT]      back to todo (or in_progress if it was started)
  gate PHASE --evidence TEXT    mark a phase gate passed (all its tasks must be done)
  report [--by module|feature]  regenerate plan/TASK_STATUS.md
  show ID                       print one task's metadata and status
Standard library only. The status file is written atomically; never edit it by hand.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import tempfile
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path

ID_RE = re.compile(r'^P([0-6])-([A-Z0-9]+)-(\d{2,3})$')
AREAS = {'backend', 'frontend', 'data', 'ai', 'infra', 'test'}
SIZES = {'S', 'M', 'L'}
STATUSES = ('todo', 'in_progress', 'blocked', 'done')
REQUIRED_TAGS = ('task', 'phase', 'module', 'feature', 'area', 'size', 'skills')
LIST_TAGS = ('depends', 'req', 'ac', 'nfr', 'api', 'table', 'screen', 'skills')
PHASE_NAMES = {0: 'Setup', 1: 'Foundation', 2: 'Inputs and Product Definition', 3: 'Prototype and Spec Pack',
               4: 'Engineering artifacts and tasks', 5: 'Change and traceability', 6: 'Hardening and release'}


def now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec='seconds')


def natkey(s: str):
    return [int(t) if t.isdigit() else t for t in re.split(r'(\d+)', s)]


# ---------------------------------------------------------------- parsing

class Task:
    def __init__(self, path: Path):
        self.path = path
        self.tags: dict[str, list[str] | str] = {}
        self.flags: set[str] = set()
        self.comments: dict[str, list[str]] = defaultdict(list)
        self.title = ''
        self.narrative: list[str] = []
        self.scenarios: list[tuple[str, set[str]]] = []
        self.errors: list[str] = []
        self._parse()

    def _parse(self):
        lines = self.path.read_text(encoding='utf-8').splitlines()
        pending: list[str] = []
        state = 'head'
        for raw in lines:
            line = raw.strip()
            if not line:
                continue
            if line.startswith('#'):
                m = re.match(r'#\s*([a-z-]+):\s*(.*)$', line)
                if m and state == 'head':
                    self.comments[m.group(1)].append(m.group(2).strip())
                continue
            if line.startswith('@'):
                pending.extend(line.split())
                continue
            if line.startswith('Feature:'):
                self.title = line[len('Feature:'):].strip()
                for t in pending:
                    self._feature_tag(t)
                pending = []
                state = 'narrative'
                continue
            if re.match(r'(Scenario|Scenario Outline|Scenario Template|Example):', line):
                name = line.split(':', 1)[1].strip()
                self.scenarios.append((name, {t.lstrip('@') for t in pending}))
                pending = []
                state = 'body'
                continue
            if line.startswith(('Background:', 'Rule:')):
                pending = []
                state = 'body'
                continue
            if state == 'narrative':
                self.narrative.append(line)
        if not self.title:
            self.errors.append('no "Feature:" line')

    def _feature_tag(self, t: str):
        t = t.lstrip('@')
        if ':' in t:
            k, v = t.split(':', 1)
            if k in LIST_TAGS:
                self.tags.setdefault(k, [])
                self.tags[k] += [x for x in v.split(',') if x]
            else:
                self.tags[k] = v
        else:
            self.flags.add(t)

    # convenience
    @property
    def id(self) -> str: return str(self.tags.get('task', ''))
    @property
    def phase(self) -> int:
        try: return int(self.tags.get('phase', -1))
        except ValueError: return -1
    def lst(self, k: str) -> list[str]: return list(self.tags.get(k, []))  # type: ignore[arg-type]
    @property
    def retired(self) -> bool: return 'retired' in self.flags


def load_tasks(plan: Path) -> list[Task]:
    files = sorted((plan / 'tasks').rglob('*.feature'))
    if not files:
        sys.exit(f'No .feature files under {plan / "tasks"}. Write the task files first (see SKILL.md, step 5).')
    return [Task(f) for f in files]


# ---------------------------------------------------------------- validate

def validate(plan: Path, quiet: bool = False) -> int:
    tasks = load_tasks(plan)
    errors: list[str] = []
    warnings: list[str] = []
    by_id: dict[str, Task] = {}
    for t in tasks:
        where = t.path.relative_to(plan)
        for e in t.errors:
            errors.append(f'{where}: {e}')
        for k in REQUIRED_TAGS:
            if not t.tags.get(k):
                errors.append(f'{where}: missing @{k}:')
        m = ID_RE.match(t.id)
        if not m:
            errors.append(f'{where}: @task:{t.id} must look like P2-QST-01')
        else:
            if str(t.phase) != m.group(1):
                errors.append(f'{where}: @phase:{t.phase} does not match the ID {t.id}')
            if not t.path.name.startswith(t.id + '-'):
                errors.append(f'{where}: file name must start with "{t.id}-"')
        if t.id in by_id:
            errors.append(f'{where}: duplicate task ID {t.id} (also {by_id[t.id].path.relative_to(plan)})')
        by_id[t.id] = t
        if t.tags.get('area') and t.tags['area'] not in AREAS:
            errors.append(f'{where}: @area:{t.tags["area"]} not one of {", ".join(sorted(AREAS))}')
        if t.tags.get('size') and t.tags['size'] not in SIZES:
            errors.append(f'{where}: @size:{t.tags["size"]} not S, M or L')
        if t.tags.get('size') == 'L' and not t.comments.get('why-large'):
            errors.append(f'{where}: @size:L needs a "# why-large:" comment (or split the task)')
        for k in ('module', 'feature'):
            v = str(t.tags.get(k, ''))
            if v and not re.fullmatch(r'[a-z0-9]+(-[a-z0-9]+)*', v):
                errors.append(f'{where}: @{k}:{v} must be kebab-case')
        if t.retired:
            if not t.comments.get('replaced-by'):
                errors.append(f'{where}: @retired needs "# replaced-by: <ID>"')
            continue
        narrative = ' '.join(t.narrative).lower()
        if not (narrative.startswith('as a') or narrative.startswith('as an')) or 'i want' not in narrative or 'so that' not in narrative:
            errors.append(f'{where}: narrative must be "As a … / I want … / So that …"')
        if not t.comments.get('docs'):
            errors.append(f'{where}: missing "# docs:" line')
        if not t.comments.get('paths'):
            errors.append(f'{where}: missing "# paths:" line')
        kinds = defaultdict(int)
        for _, tags in t.scenarios:
            for k in ('positive', 'negative', 'affected', 'integration', 'e2e', 'a11y'):
                if k in tags:
                    kinds[k] += 1
        for k in ('positive', 'negative', 'affected'):
            if not kinds[k]:
                errors.append(f'{where}: needs at least one @{k} scenario')
        if t.tags.get('area') in ('backend', 'ai') and t.lst('api') and not kinds['integration']:
            errors.append(f'{where}: backend task with @api: needs an @integration scenario')
        untagged = [n for n, tags in t.scenarios if not tags & {'positive', 'negative', 'affected', 'integration', 'e2e', 'a11y'}]
        for n in untagged:
            errors.append(f'{where}: scenario "{n}" has no flow tag (@positive, @negative, @affected, @integration, @e2e or @a11y)')
        if len(t.scenarios) > 10:
            warnings.append(f'{where}: {len(t.scenarios)} scenarios; consider splitting')
        if t.tags.get('area') == 'frontend' and not t.lst('screen') and 'shell' not in str(t.tags.get('module')):
            warnings.append(f'{where}: frontend task without @screen:')

    live = {i: t for i, t in by_id.items() if not t.retired}
    # dependencies
    for t in live.values():
        for d in t.lst('depends'):
            if d not in by_id:
                errors.append(f'{t.id}: depends on unknown task {d}')
            elif by_id[d].retired:
                errors.append(f'{t.id}: depends on retired task {d}')
            elif by_id[d].phase > t.phase:
                errors.append(f'{t.id}: depends on {d}, which is in a later phase')
            elif d == t.id:
                errors.append(f'{t.id}: depends on itself')
    cycle = find_cycle({i: [d for d in t.lst('depends') if d in live] for i, t in live.items()})
    if cycle:
        errors.append('dependency cycle: ' + ' -> '.join(cycle))

    # coverage
    inv_path = plan / 'inventory.json'
    coverage_lines = []
    if not inv_path.exists():
        errors.append('plan/inventory.json is missing: run scripts/inventory.py first')
    else:
        inv = json.loads(inv_path.read_text(encoding='utf-8'))
        def covered(tag, area=None):
            s = set()
            for t in live.values():
                if area and t.tags.get('area') not in area:
                    continue
                s |= set(t.lst(tag))
            return s
        checks = [
            ('Requirements', [r['id'] for r in inv['requirements']], covered('req'), {r['id']: r['priority'] for r in inv['requirements']}),
            ('NFRs', [n['id'] for n in inv['nfrs']], covered('nfr'), None),
            ('Acceptance criteria', [a['id'] for a in inv['acceptance_criteria']], covered('ac'), None),
            ('API operations (backend/ai tasks)', [o['id'] for o in inv['operations']], covered('api', {'backend', 'ai'}), None),
            ('Tables (data tasks)', inv['tables'], covered('table', {'data'}), None),
            ('Screens (frontend tasks)', [s['board'] for s in inv['screens']], {x.split('-')[0] for x in covered('screen', {'frontend'})}, None),
        ]
        for label, want, have, prio in checks:
            missing = [w for w in want if w not in have]
            coverage_lines.append(f'  {label:36} {len(want) - len(missing):3} / {len(want)}')
            for w in missing:
                if prio and prio.get(w) in ('Should', 'Could'):
                    warnings.append(f'not covered: {label} {w} ({prio[w]})')
                else:
                    errors.append(f'not covered: {label} {w}')
        known_ops = {o['id'] for o in inv['operations']}
        known_tables = set(inv['tables'])
        known_reqs = {r['id'] for r in inv['requirements']}
        known_skills = set(inv.get('coding_skills', []))
        for t in live.values():
            for o in t.lst('api'):
                if o not in known_ops: errors.append(f'{t.id}: @api:{o} is not an operationId in openapi.yaml')
            for x in t.lst('table'):
                if x not in known_tables: errors.append(f'{t.id}: @table:{x} is not a table in schema.sql')
            for r in t.lst('req'):
                if r not in known_reqs: errors.append(f'{t.id}: @req:{r} is not in the requirement register')
            for s in t.lst('skills'):
                if known_skills and s not in known_skills: warnings.append(f'{t.id}: @skills:{s} is not one of the 14 coding skills')

    # summary
    per_phase = defaultdict(int)
    for t in live.values():
        per_phase[t.phase] += 1
    if not quiet:
        print(f'{len(live)} tasks ({len(by_id) - len(live)} retired) in {len(per_phase)} phases: ' +
              ', '.join(f'P{p}={n}' for p, n in sorted(per_phase.items())))
        if coverage_lines:
            print('Coverage:'); print('\n'.join(coverage_lines))
        for w in warnings: print('WARNING ' + w)
        for e in errors: print('ERROR   ' + e)
        print(f'{len(errors)} errors, {len(warnings)} warnings')
    return 1 if errors else 0


def find_cycle(graph: dict[str, list[str]]):
    color: dict[str, int] = {}
    stack: list[str] = []
    def visit(n):
        color[n] = 1; stack.append(n)
        for m in graph.get(n, []):
            if color.get(m) == 1:
                return stack[stack.index(m):] + [m]
            if color.get(m) is None:
                c = visit(m)
                if c: return c
        color[n] = 2; stack.pop()
        return None
    for n in sorted(graph, key=natkey):
        if color.get(n) is None:
            c = visit(n)
            if c: return c
    return None


# ---------------------------------------------------------------- status file

def status_path(plan: Path) -> Path: return plan / 'task-status.json'


def load_status(plan: Path) -> dict:
    p = status_path(plan)
    if not p.exists():
        sys.exit('plan/task-status.json not found: run "task_status.py init" first.')
    return json.loads(p.read_text(encoding='utf-8'))


def save_status(plan: Path, st: dict):
    st['updated_at'] = now()
    p = status_path(plan)
    fd, tmp = tempfile.mkstemp(dir=p.parent, prefix='.task-status.', suffix='.json')
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        json.dump(st, f, indent=2, ensure_ascii=False); f.write('\n')
    os.replace(tmp, p)
    write_report(plan, st)


def task_entry(t: Task, plan: Path) -> dict:
    return {'title': t.title, 'phase': t.phase, 'module': t.tags.get('module'), 'feature': t.tags.get('feature'),
            'area': t.tags.get('area'), 'size': t.tags.get('size'), 'depends': t.lst('depends'),
            'file': str(t.path.relative_to(plan.parent)) if plan.parent in t.path.parents else str(t.path)}


def merge(plan: Path, st: dict | None) -> dict:
    tasks = [t for t in load_tasks(plan) if not t.retired]
    st = st or {'plan_version': 1, 'created_at': now(), 'tasks': {}, 'phases': {}, 'history': []}
    seen = set()
    for t in tasks:
        e = st['tasks'].get(t.id, {'status': 'todo', 'agent': None, 'started_at': None, 'completed_at': None,
                                     'commit': None, 'pr': None, 'tests': None, 'blocked_reason': None, 'notes': []})
        e.update(task_entry(t, plan))
        st['tasks'][t.id] = e
        seen.add(t.id)
    for tid in list(st['tasks']):
        if tid not in seen:
            st['tasks'][tid]['status'] = st['tasks'][tid].get('status', 'todo')
            st['tasks'][tid]['retired'] = True
    for p in sorted({t.phase for t in tasks}):
        st['phases'].setdefault(str(p), {'name': PHASE_NAMES.get(p, f'Phase {p}'), 'gate': 'open', 'gate_passed_at': None, 'evidence': None})
    st['tasks'] = dict(sorted(st['tasks'].items(), key=lambda kv: (kv[1]['phase'], natkey(kv[0]))))
    return st


def log(st: dict, tid: str | None, frm: str | None, to: str, agent: str | None, note: str | None):
    st['history'].append({'at': now(), 'task': tid, 'from': frm, 'to': to, 'agent': agent, 'note': note})


def get(st: dict, tid: str) -> dict:
    e = st['tasks'].get(tid)
    if not e or e.get('retired'):
        sys.exit(f'Unknown or retired task {tid}.')
    return e


def open_phase(st: dict) -> int | None:
    for p in sorted(st['phases'], key=int):
        if st['phases'][p]['gate'] != 'passed':
            return int(p)
    return None


def deps_done(st: dict, e: dict) -> list[str]:
    return [d for d in e['depends'] if st['tasks'].get(d, {}).get('status') != 'done']


# ---------------------------------------------------------------- commands

def cmd_next(plan, a):
    st = load_status(plan)
    live = {k: v for k, v in st['tasks'].items() if not v.get('retired')}
    mine = [k for k, v in live.items() if v['status'] == 'in_progress' and (not a.agent or v.get('agent') == a.agent)]
    if mine:
        print_task(plan, st, mine[0], 'Resume (already in progress)'); return 0
    ph = open_phase(st)
    if ph is None:
        print('Every phase gate has passed. The plan is complete.'); return 0
    ready = [k for k, v in live.items() if v['phase'] <= ph and v['status'] == 'todo' and not deps_done(st, v)]
    if ready:
        print_task(plan, st, ready[0], f'Next task (phase {ph} · {st["phases"][str(ph)]["name"]})'); return 0
    in_phase = [k for k, v in live.items() if v['phase'] == ph]
    if all(live[k]['status'] == 'done' for k in in_phase):
        print(f'All {len(in_phase)} tasks of phase {ph} are done. Check gate G{ph} in BUILD_PLAN.md, then run: task_status.py gate {ph} --evidence "..."')
        return 0
    blocked = [k for k in in_phase if live[k]['status'] == 'blocked']
    others = [k for k in in_phase if live[k]['status'] == 'in_progress']
    print(f'No ready task in phase {ph}.')
    for k in blocked: print(f'  blocked     {k}: {live[k].get("blocked_reason")}')
    for k in others: print(f'  in progress {k} ({live[k].get("agent")})')
    waiting = [k for k in in_phase if live[k]['status'] == 'todo']
    for k in waiting: print(f'  waiting     {k} on {", ".join(deps_done(st, live[k]))}')
    return 2


def print_task(plan, st, tid, heading):
    e = st['tasks'][tid]
    print(f'{heading}: {tid} · {e["title"]}')
    print(f'  file:    {e["file"]}')
    print(f'  module:  {e["module"]} · feature: {e["feature"]} · area: {e["area"]} · size: {e["size"]}')
    print(f'  depends: {", ".join(e["depends"]) or "none"}')
    print(f'  status:  {e["status"]}' + (f' ({e.get("agent")})' if e.get('agent') else ''))


def cmd_start(plan, a):
    st = load_status(plan); e = get(st, a.id)
    if e['status'] == 'done':
        sys.exit(f'{a.id} is already done.')
    if e['status'] == 'blocked':
        sys.exit(f'{a.id} is blocked ({e.get("blocked_reason")}). Run unblock first.')
    if e['status'] == 'in_progress' and e.get('agent') not in (None, a.agent):
        sys.exit(f'{a.id} is held by {e.get("agent")}.')
    waiting = deps_done(st, e)
    if waiting:
        sys.exit(f'{a.id} waits on {", ".join(waiting)}.')
    ph = open_phase(st)
    if ph is not None and e['phase'] > ph:
        sys.exit(f'{a.id} is in phase {e["phase"]}, but gate G{ph} has not passed.')
    frm = e['status']
    e.update(status='in_progress', agent=a.agent, started_at=e.get('started_at') or now())
    log(st, a.id, frm, 'in_progress', a.agent, None)
    save_status(plan, st)
    print(f'{a.id} in progress. Read {e["file"]}, then write the scenario tests first.')


def cmd_done(plan, a):
    st = load_status(plan); e = get(st, a.id)
    if e['status'] != 'in_progress':
        sys.exit(f'{a.id} is {e["status"]}; only an in-progress task can be done (run start first).')
    if a.tests_failed != 0:
        sys.exit(f'{a.id}: {a.tests_failed} tests fail. A task with failing tests is not done.')
    if a.tests_passed <= 0:
        sys.exit(f'{a.id}: report the passing test count (--tests-passed). Every scenario needs a test.')
    waiting = deps_done(st, e)
    if waiting:
        sys.exit(f'{a.id}: dependencies not done: {", ".join(waiting)}.')
    before_ready = {k for k, v in st['tasks'].items() if v['status'] == 'todo' and not deps_done(st, v)}
    e.update(status='done', completed_at=now(), commit=a.commit, pr=a.pr, blocked_reason=None,
             tests={'passed': a.tests_passed, 'failed': 0})
    if a.note: e['notes'].append({'at': now(), 'text': a.note})
    log(st, a.id, 'in_progress', 'done', e.get('agent'), a.note)
    save_status(plan, st)
    after_ready = {k for k, v in st['tasks'].items() if v['status'] == 'todo' and not deps_done(st, v) and not v.get('retired')}
    unblocked = sorted(after_ready - before_ready, key=natkey)
    print(f'{a.id} done. Status file and TASK_STATUS.md updated: commit them with this task.')
    if unblocked:
        ph_open = open_phase(st)
        now_ready = [k for k in unblocked if ph_open is None or st['tasks'][k]['phase'] <= ph_open]
        later = [k for k in unblocked if k not in now_ready]
        if now_ready: print('Now ready: ' + ', '.join(now_ready))
        if later: print('Ready once the earlier gate passes: ' + ', '.join(later))
    ph = e['phase']
    if all(v['status'] == 'done' for v in st['tasks'].values() if v['phase'] == ph and not v.get('retired')):
        print(f'Phase {ph} is complete. Check gate G{ph}, then run: task_status.py gate {ph} --evidence "..."')


def cmd_block(plan, a):
    st = load_status(plan); e = get(st, a.id)
    if e['status'] == 'done':
        sys.exit(f'{a.id} is done; raise a plan change instead.')
    frm = e['status']
    e.update(status='blocked', blocked_reason=a.reason, blocked_from=frm)
    log(st, a.id, frm, 'blocked', e.get('agent') or a.agent, a.reason)
    save_status(plan, st)
    print(f'{a.id} blocked: {a.reason}')


def cmd_unblock(plan, a):
    st = load_status(plan); e = get(st, a.id)
    if e['status'] != 'blocked':
        sys.exit(f'{a.id} is not blocked.')
    to = 'in_progress' if e.get('started_at') and e.get('blocked_from') == 'in_progress' else 'todo'
    e.update(status=to, blocked_reason=None)
    if a.note: e['notes'].append({'at': now(), 'text': a.note})
    log(st, a.id, 'blocked', to, e.get('agent'), a.note)
    save_status(plan, st)
    print(f'{a.id} is {to} again.')


def cmd_gate(plan, a):
    st = load_status(plan); p = str(a.phase)
    if p not in st['phases']:
        sys.exit(f'No phase {p}.')
    left = [k for k, v in st['tasks'].items() if v['phase'] == a.phase and v['status'] != 'done' and not v.get('retired')]
    if left:
        sys.exit(f'Gate G{p} cannot pass: not done: {", ".join(left)}')
    earlier = [q for q in st['phases'] if int(q) < a.phase and st['phases'][q]['gate'] != 'passed']
    if earlier:
        sys.exit(f'Earlier gates still open: {", ".join("G" + q for q in earlier)}')
    st['phases'][p].update(gate='passed', gate_passed_at=now(), evidence=a.evidence)
    log(st, None, 'open', f'gate G{p} passed', a.agent, a.evidence)
    save_status(plan, st)
    print(f'Gate G{p} passed. Phase {a.phase + 1} tasks are now available.')


def cmd_show(plan, a):
    st = load_status(plan); get(st, a.id)
    print(json.dumps(st['tasks'][a.id], indent=2, ensure_ascii=False))


def write_report(plan: Path, st: dict, by: str = 'module'):
    live = {k: v for k, v in st['tasks'].items() if not v.get('retired')}
    total = len(live); done = sum(v['status'] == 'done' for v in live.values())
    L = ['# Engineering Co-Pilot · Task status', '',
         f'Generated from `plan/task-status.json` at {st.get("updated_at", now())}. Do not edit by hand; run `task_status.py report`.', '',
         f'**{done} of {total} tasks done ({(100 * done // total) if total else 0}%).** '
         + ', '.join(f'{sum(v["status"] == s for v in live.values())} {s.replace("_", " ")}' for s in STATUSES) + '.', '',
         '## Phases', '', '| Phase | Name | Done | In progress | Blocked | To do | Gate |', '| --- | --- | --- | --- | --- | --- | --- |']
    for p in sorted(st['phases'], key=int):
        ts = [v for v in live.values() if str(v['phase']) == p]
        g = st['phases'][p]
        gate = f'passed {g["gate_passed_at"][:10]}' if g['gate'] == 'passed' else 'open'
        L.append(f'| {p} | {g["name"]} | {sum(v["status"] == "done" for v in ts)} / {len(ts)} | {sum(v["status"] == "in_progress" for v in ts)} | '
                 f'{sum(v["status"] == "blocked" for v in ts)} | {sum(v["status"] == "todo" for v in ts)} | {gate} |')
    blocked = [(k, v) for k, v in live.items() if v['status'] == 'blocked']
    if blocked:
        L += ['', '## Blocked', '', '| Task | Title | Reason |', '| --- | --- | --- |']
        L += [f'| {k} | {v["title"]} | {v.get("blocked_reason") or ""} |' for k, v in blocked]
    for p in sorted(st['phases'], key=int):
        L += ['', f'## Phase {p} · {st["phases"][p]["name"]}']
        groups = defaultdict(list)
        for k, v in live.items():
            if str(v['phase']) == p:
                groups[v.get(by) or 'other'].append((k, v))
        for g in sorted(groups):
            items = groups[g]
            L += ['', f'### {g} ({sum(v["status"] == "done" for _, v in items)} / {len(items)})', '',
                  '| Task | Title | Area | Status | Depends on | Updated |', '| --- | --- | --- | --- | --- | --- |']
            for k, v in items:
                upd = (v.get('completed_at') or v.get('started_at') or '')[:16].replace('T', ' ')
                L.append(f'| {k} | {v["title"]} | {v["area"]} | {v["status"].replace("_", " ")} | {", ".join(v["depends"]) or ""} | {upd} |')
    recent = st['history'][-15:][::-1]
    if recent:
        L += ['', '## Recent changes', '', '| When (UTC) | Task | Change | By | Note |', '| --- | --- | --- | --- | --- |']
        L += [f'| {h["at"][:16].replace("T", " ")} | {h["task"] or ""} | {h["from"] or ""} → {h["to"]} | {h.get("agent") or ""} | {h.get("note") or ""} |' for h in recent]
    (plan / 'TASK_STATUS.md').write_text('\n'.join(L) + '\n', encoding='utf-8')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--plan', default='plan', help='plan folder (default: ./plan)')
    sub = ap.add_subparsers(dest='cmd', required=True)
    sub.add_parser('validate')
    sub.add_parser('init')
    sub.add_parser('sync')
    s = sub.add_parser('next'); s.add_argument('--agent')
    s = sub.add_parser('start'); s.add_argument('id'); s.add_argument('--agent')
    s = sub.add_parser('done'); s.add_argument('id'); s.add_argument('--commit'); s.add_argument('--pr')
    s.add_argument('--tests-passed', type=int, required=True); s.add_argument('--tests-failed', type=int, required=True); s.add_argument('--note')
    s = sub.add_parser('block'); s.add_argument('id'); s.add_argument('--reason', required=True); s.add_argument('--agent')
    s = sub.add_parser('unblock'); s.add_argument('id'); s.add_argument('--note')
    s = sub.add_parser('gate'); s.add_argument('phase', type=int); s.add_argument('--evidence', required=True); s.add_argument('--agent')
    s = sub.add_parser('report'); s.add_argument('--by', choices=['module', 'feature'], default='module')
    s = sub.add_parser('show'); s.add_argument('id')
    a = ap.parse_args()
    plan = Path(a.plan)
    if a.cmd == 'validate':
        sys.exit(validate(plan))
    if a.cmd == 'init':
        if status_path(plan).exists():
            sys.exit('plan/task-status.json exists. Use "sync" to add tasks without losing status.')
        if validate(plan, quiet=True):
            sys.exit('The plan has validation errors; run "validate" and fix them first.')
        st = merge(plan, None); log(st, None, None, 'plan initialised', None, f'{len(st["tasks"])} tasks')
        save_status(plan, st); print(f'Created plan/task-status.json with {len(st["tasks"])} tasks and plan/TASK_STATUS.md.'); return
    if a.cmd == 'sync':
        if validate(plan, quiet=True):
            sys.exit('The plan has validation errors; run "validate" and fix them first.')
        st = load_status(plan); n0 = len(st['tasks']); st = merge(plan, st); st['plan_version'] = st.get('plan_version', 1) + 1
        log(st, None, None, f'plan synced to version {st["plan_version"]}', None, f'{len(st["tasks"]) - n0} tasks added')
        save_status(plan, st); print(f'Synced: {len(st["tasks"])} tasks (plan version {st["plan_version"]}).'); return
    if a.cmd == 'report':
        st = load_status(plan); write_report(plan, st, a.by); print(f'Wrote plan/TASK_STATUS.md (grouped by {a.by}).'); return
    sys.exit({'next': cmd_next, 'start': cmd_start, 'done': cmd_done, 'block': cmd_block, 'unblock': cmd_unblock,
              'gate': cmd_gate, 'show': cmd_show}[a.cmd](plan, a) or 0)


if __name__ == '__main__':
    main()
