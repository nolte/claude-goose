---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "41"
classification: "bug"
secondary-classes: ["infra"]
route: "direct"
status: approved
created: "2026-12-26"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #41 — task ci:prose lints .audits/ although the prose hook filters it
- **URL**: https://github.com/nolte/claude-goose/issues/41
- **Labels**: bug, cicd
- **Linked items**: found while working on #34 (merged as #39); no linked PR
- **Prior art checked**: no open or closed PR references #41 (`gh pr list --search "41 in:body"` returned `[]`); no `project/features/` or roadmap entry
- **Working copy**: `/home/nolte/repos/.worktrees/claude-goose/ci-prose-single-filter`; detect=200; created via fallback `git worktree add -b fix/ci-prose-single-filter` off `origin/develop` at `b67f6c6`; ignore check `git check-ignore -q` on this path: ignored=1

## Classification

- **Primary class**: bug
- **Secondary class(es)**: infra (local gate tooling, not a red CI run, so no hand-off to `workflow-health-triage`)
- **Rationale**: a per-class target and the gate reach different verdicts on the same tree; shipped behaviour is wrong.
- **Asserted cause verified**: confirmed at `origin/develop` `b67f6c6`: `Taskfile.yml:57` filters `^(\.specify|\.claude)/`, `scripts/check-prose.sh:32` filters `^(\.specify|\.claude|\.audits)/`; the `prose` hook's entry is `./scripts/check-prose.sh` (`.pre-commit-config.yaml:70`).
- **Requirements gate**: no artefact under `project/requirements/` for this issue. The issue carries two testable acceptance criteria and a verified cause; an operator override is requested at the single gate instead of an interview.

## Scope

- **In scope**: one definition of the prose file set, shared by `task ci:prose` and the `prose` hook; the same repair for the two sibling targets the class sweep found diverging; the decision on a class guard.
- **Out of scope**: the prose findings inside `.audits/` themselves (excluded on purpose, `scripts/check-prose.sh:28-31`); any change to the hook set or to `task ci`.

## Route

- **Decision**: direct
- **Rationale**: one coherent outcome, one PR strand, no roadmap item.

## Work packages

### P1 — `ci:prose` delegates to the hook

- **Problem statement**: `Taskfile.yml` target `ci:prose` carries its own copy of the sync step and the file filter.
- **Acceptance criteria**: `ci:prose` contains no file filter of its own and runs `pre-commit run prose --hook-stage manual --all-files`, the same command `task ci` runs; `task ci:prose` exits 0 in the worktree; `task ci` stays green.
- **Touched files / artifacts**: `Taskfile.yml`
- **Specialist**: no matching specialised agent — generalist remediation (a three-line Taskfile edit; the catalog holds pipeline design and review specialists, none that edits a single Taskfile target)
- **Depends on**: none

### P2 — class sweep: `ci:recipe-schema` and `ci:recipe-parse`

- **Problem statement**: established by measurement: both targets check only `{{.RECIPE}}` (`process/goose-implementation-review/recipe.yaml`), while their hooks match `^(process/goose-implementation-review/(bindings/goose/)?recipe|recipes/[^/]+/recipe)\.yaml$`, which on `origin/develop` also selects `recipes/baseline-drift-check/recipe.yaml`. Same class: per-class target and gate do not cover the same file set.
- **Acceptance criteria**: both targets run `pre-commit run <hook> --all-files` (`--hook-stage manual` for `recipe-parse`); each exits 0; the `RECIPE` var is removed if nothing else uses it. `ci:links` already calls the hook's own script without arguments and needs no change.
- **Touched files / artifacts**: `Taskfile.yml`, `specs/003-cicd-release-pipeline/contracts/static-gate.md` only if a statement there becomes false
- **Specialist**: no matching specialised agent — generalist remediation
- **Depends on**: P1 (same file)

### P3 — class guard (operator decision at the gate)

- **Problem statement**: nothing refuses a future per-class target that re-implements a hook's file selection.
- **Acceptance criteria**: option A, a guard: a check in `.pre-commit-config.yaml` fails when a `ci:<class>` target in `Taskfile.yml` runs anything other than `pre-commit run …`; it is shown failing on the pre-fix Taskfile and passing after. This adds a twelfth check class and its documentation. Option B, no guard: after P1 and P2 no target owns a file selection any more, and a note in the issue records that the remaining protection is the convention "targets delegate to hooks".
- **Touched files / artifacts**: A: `.pre-commit-config.yaml`, `scripts/check-taskfile-delegation.sh`, `CLAUDE.md`, `OMISSIONS.md` if it names the class count; B: none
- **Specialist**: no matching specialised agent — generalist remediation
- **Depends on**: P2

## Existing installations / upgrade / rollback

not applicable — the change touches only the repository's own developer gate (`Taskfile.yml`, optionally one hook); no persisted state, consumer configuration key, invocation name or artifact path of the `nolte-goose` plugin changes.

## Dependency ordering

P1 → P2 → P3

## Risks

- `pre-commit run prose --all-files` needs the manual stage flag, otherwise the hook is skipped and the target passes vacuously. Mitigation: verify the output line `prose lint class (vale) ... Passed`, not only exit 0.
- The issue's figure of 1921 errors was measured on another tree and is unestablished here. Mitigation: re-measure the pre-fix `task ci:prose` in the worktree before the edit.

## Open questions

- Guard option A or B (asked at the single gate).

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| `ci:recipe-schema` / `ci:recipe-parse` skip `recipes/baseline-drift-check/recipe.yaml`, which their hooks check | class sweep | planned as P2 | `git ls-tree -r --name-only origin/develop \| grep -E '<hook files regex>'` lists two files; the targets pass one | #41 |
| No blocking finding; stage flags, `files:` matches, removed var, Taskfile structure confirmed | diff review @ 6abbbfb (nolte-shared:cicd-pipeline-reviewer) | no action | read of the six named files | — |
| Recipe targets pass vacuously when the hook pattern matches nothing | diff review @ 6abbbfb | filed | pre-commit reports Skipped, exit 0, on an empty match | #42 |
| `specs/004-portable-process-logic/tasks.md:100`, `plan.md:161` name the removed `RECIPE` var | diff review @ 6abbbfb | fixed directly | `git grep RECIPE` | #41 |
| `static-gate.md:30` still singular | diff review @ 6abbbfb | fixed directly | read | #41 |

## Dispatch log
2026-12-26 P1, P2 generalist remediation — three targets delegate to their hooks; task ci green, task ci:prose Passed (pre-fix: 1922 errors)
2026-12-26 P3 no guard (operator, single gate) — note posted to #41
