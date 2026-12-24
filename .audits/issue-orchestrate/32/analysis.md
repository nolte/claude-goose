---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "32"
classification: "bug"
secondary-classes: []
route: "direct"
status: approved
created: "2026-12-24"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #32 — recipe-migrate: six weaknesses found by the first run as an installed skill
- **URL**: https://github.com/nolte/claude-goose/issues/32
- **Labels**: bug, skills
- **Linked items**: none (`closedByPullRequestsReferences` empty; no open PR references #32). Author
  `nolte` (repository owner, trusted); zero comments.
- **Prior art checked**: `tests/goose-implementation-review/RESULTS.md:712-762` (both earlier
  `recipe-migrate` entries say the installed skill was not run); `.audits/issue-backlog-partition/2026-12-24.md`
  (predates #32, no record for it); `project/features/`, `project/roadmap.md` do not exist.
- **Working copy**: `/home/nolte/repos/.worktrees/claude-goose/issue-32-recipe-migrate`, branch
  `fix/recipe-migrate-first-run-weaknesses` off `origin/develop` at `c272b98`; detect=200; created via
  fallback `git worktree add -b`; ignore check `git check-ignore -q` on this path: ignored=1
- **Requirements gate**: no artefact under `project/requirements/` covers #32. Proposed operator
  override, to be confirmed at the single gate: the issue is the author's own defect report with
  line-anchored findings and four acceptance criteria; an interview would restate it.
  `implementation-plan-author` needs that artefact, so the decomposition below is inline.

## Classification

- **Primary class**: bug
- **Secondary class(es)**: none
- **Rationale**: shipped skill text mishandles two inputs (findings 1, 2) and is ambiguous in four
  places; no artifact format changes, so it is not a spec-change.
- **Asserted cause verified**:
  - Finding 1 — confirmed by reading: `skills/recipe-migrate/SKILL.md:125-127` treats a fail on
    "Both version fields are present" as a migration defect and `:121-122` restores "for every slug of
    the run"; precondition 4 (`:75-79`) checks only the lifecycle version, so a missing
    `**Review process version**:` header reaches `validate` after the writes. The only pre-check is the
    parser's (`:98-101`). Established by reading; the run behaviour itself is the issue author's
    report, not re-run here.
  - Finding 2 — confirmed by measurement:
    `git show 49b02ca:project/recipes/baseline-drift-check/requirements.md` records
    `**Lifecycle version**: 0.3.0`, and `scripts/check-recipe-requirement-ids.sh` on it exits 1 with
    `FAIL …:19:renamed R-<n> to RR-<n>.` <!-- recipe-requirement-ids: allow -->
    `references/transforms.md:191-192` keeps an earlier record as it is; the id set
    (`:66-79`) holds declared ids only, so the placeholder is never renamed.
  - Findings 3–6 and the minor one — confirmed by reading the cited lines (`SKILL.md:72-73`, `:75-84`,
    `:97-98`, `:108-111`, `:159-161`; `transforms.md:173-180`).

## Scope

- **In scope**: the six findings and the gotcha wording in `skills/recipe-migrate/`; the version
  raise; the contract's refusals; two fixture runs (findings 1 and 2) recorded in `RESULTS.md`.
- **Out of scope**: the seven scenarios the issue lists under "Not exercised by that run". They are
  not acceptance criteria; they stay named in the `RESULTS.md` "Not run" line. No new transform step,
  no change to `recipe-plan`, `recipe-implement` or `recipe-requirements-elicit`.

## Route

- **Decision**: direct
- **Rationale**: one outcome (the skill handles what its first run found), one PR strand, no roadmap
  item.

## Work packages

### P1 — Pre-existing requirement defects stop one slug before any write (finding 1)

- **Problem statement**: a requirement artifact that already fails a `validate` item the migration
  cannot repair is discovered only after the writes and rolls back every slug of the run.
- **Acceptance criteria**: the skill checks, before composing, what `validate` will check and no
  pending step repairs (at least: both version headers present); such a slug is stopped alone, named
  with the item, with nothing written; the other slugs of the run proceed. A post-write `validate`
  fail on the three named items remains a migration defect with the full restore.
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P2 — A `migrated` file passes the id gate despite an earlier record (finding 2)

- **Problem statement**: an earlier hand-written migration record that spells the retired id shape
  is kept verbatim, so the result fails `recipe-requirement-ids`.
- **Acceptance criteria**: `references/transforms.md` carries a rule for an earlier record that
  names the retired shape (recommended: reword that mention to name only the new shape, shown in the
  step-4 diff and named in the report; never the `allow` marker, which `transforms.md:33-35` forbids
  in artifacts); the rule also applies to a file whose remaining steps change no content.
  `scripts/check-recipe-requirement-ids.sh` exits 0 on the migrated `49b02ca` fixture.
- **Touched files / artifacts**: `skills/recipe-migrate/references/transforms.md`,
  `skills/recipe-migrate/SKILL.md` (report, gotcha)
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P3 — Findings 3 to 6 and the gotcha wording

- **Problem statement**: four places where the text cannot be followed literally or leaves a case
  open.
- **Acceptance criteria**, each either fixed or recorded as accepted with its reason in the PR:
  - F3: the text says where composed and kept content lives (recommended: a temporary directory
    outside the working repository, removed at the end; §Output scoped to the working repository).
  - F4: the per-step provenance clauses are fixed wording and the re-wrap rule covers the fragment
    before a replaced sentence. Recommended *accepted remainder*: the sentence for an asked field
    quotes the author's basis and stays free, so only files without an asked field are byte-checkable.
  - F5: precondition 3 covers several named slugs.
  - F6: the path check runs before anything is read at that path.
  - Minor: the `${CLAUDE_PLUGIN_ROOT}` gotcha reads correctly when plugin and working repository are
    one directory.
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`,
  `skills/recipe-migrate/references/transforms.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: P1, P2 (same files; one dispatch, in order)

### P4 — Version, contract and every other statement the change makes false

- **Problem statement**: the lifecycle version and the 005 contract must follow the changed refusals.
- **Acceptance criteria**: `skills/VERSION.md` raised by its own semantics (a new refusal for input
  the previous version mishandled is MINOR → 0.5.0, unless the specialist shows PATCH applies) with a
  history row; `specs/005-recipe-lifecycle-skills/contracts/skill-interfaces.md` §`recipe-migrate`
  Refusals lists each changed refusal; a corpus grep for the changed wording and the version
  (`CLAUDE.md`, `README.md`, `skills/README.md`, `specs/005-…/`) leaves no stale statement;
  `speckit-artifact-sync-reviewer` reports nothing open.
- **Touched files / artifacts**: `skills/VERSION.md`, `specs/005-recipe-lifecycle-skills/contracts/skill-interfaces.md`,
  others only where the grep hits
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`; read-only check by the project agent
  `speckit-artifact-sync-reviewer`
- **Depends on**: P1, P2, P3

### P5 — Fixture runs for findings 1 and 2, recorded

- **Problem statement**: the acceptance asks for a run showing each changed behaviour.
- **Acceptance criteria**: on fixtures outside the repository, the changed skill text is followed by
  a context that did not write it. Run A: `all` over one sound old-format slug and one whose
  `requirements.md` lacks a version header → the second is stopped before any write, the first is
  `migrated`. Run B: the `49b02ca` artifacts → `migrated`, id gate exits 0, `goose run --explain`
  exits 0. Both recorded in `tests/goose-implementation-review/RESULTS.md` with what was measured,
  how the skill was invoked, and what stays not run.
- **Touched files / artifacts**: `tests/goose-implementation-review/RESULTS.md`
- **Specialist**: no matching specialised agent — generalist remediation (no catalog entry runs a
  skill on fixtures and records the measurement)
- **Depends on**: P1, P2, P3, P4

## Existing installations / upgrade / rollback

Health gate: none (Claude Code plugin). Surfaces an installed version reads: the invocation name
`recipe-migrate` (unchanged), the artifact format (unchanged: no new section in `transforms.md`, so
the migration target stays 0.4.0 and existing 0.4.0 artifacts stay current), no persisted state
(`resumable: false`).

| Package | Upgraded state | Update health gate | What a rollback restores and what it can't | Proving check |
|---|---|---|---|---|
| P1–P3 | the skill refuses one more input up front and rewords an earlier record | none (plugin); invocation name, artifact format | the previous text; a file already migrated with a reworded record stays reworded | P5 runs; `git diff c272b98 -- skills/*/SKILL.md \| grep '^[-+]name:'` empty |
| P4 | `skills/VERSION.md` above the transform target | none (plugin); precondition 2 reads it (`SKILL.md:69-71`) | the previous version number | precondition 2 holds: version ≥ last `to` (0.4.0) |

P5: not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path.

## Dependency ordering

P1 → P2 → P3 → P4 (one specialist dispatch, in this order) → P5 → verify.

## Risks

- A reworded earlier record edits text another author wrote. Mitigation: only the retired-shape
  mention changes, it is shown in the step-4 diff and approved there.
- The pre-check duplicates `validate` items in a second skill. Mitigation: the skill names the items
  and delegates to `validate` where it can run before the write, instead of restating their rules.
- The version raise could make a reader expect a 0.5.0 transform. Mitigation: `transforms.md:22-25`
  already says a step without a format change has no section; the history row repeats it.
- No security-sensitive path is touched (Markdown skill text; no script, workflow or binding).

## Open questions

- Operator override of the requirements gate: given at the single gate, 2026-12-24 (answer "approve").
- F2: reword — approved as recommended. F4: accepted remainder — approved as recommended.

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|

## Dispatch log
