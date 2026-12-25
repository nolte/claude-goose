---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "35"
classification: "bug"
secondary-classes: ["docs"]
route: "direct"
status: approved
created: "2026-12-25"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #35 — recipe-migrate: two decisions left open by #33
- **URL**: https://github.com/nolte/claude-goose/issues/35
- **Labels**: skills
- **Linked items**: #32 (origin), #33 (merged as `bb74904`, left both points unchanged on purpose)
- **Prior art checked**: no open or closed PR references #35 (`gh pr list --state all --search "35 in:body"`
  returned `[]`); no `project/features/` or `project/roadmap.md` exists; `project/requirements/` holds only
  `baseline-drift-check.md`.
- **Working copy**: `/home/nolte/repos/.worktrees/claude-goose/issue-35`, branch
  `fix/35-recipe-migrate-open-decisions` off `origin/develop` @ `bb74904`; detect=200 (the Taskfile has no
  `worktree:add` target); created via fallback `git worktree add -b`; ignore check `git check-ignore -q` on
  this path: ignored=1
- **Trust**: the issue author is `nolte`, the repository owner and operator. The issue has no comments.
- **Requirements gate**: no requirement artefact exists for this issue. **Operator override recorded
  2026-12-25**: the requirements are the issue text plus the three decisions below, given by the operator in
  this run.

## Operator decisions (2026-12-25)

1. **`confirmed` with `Teach-back: none`**: keep the stop. The author sets `State` first. The confirmation of
   the 0.1.0 → 0.2.0 step announces that consequence.
2. **Length of the number**: narrow the id set to one or two digits. A longer declared id is a stop for the
   slug, like the other foreign shapes. The retired shape and the gate script stay as they are.
3. **The unreproduced note**: settle it with a fixture in this run and fix it if it shows.

## Classification

- **Primary class**: bug
- **Secondary class(es)**: docs
- **Rationale**: two parts of one shipped skill contract disagree (the id set against the retired shape), and
  the skill produces an artifact its own later run refuses without saying so; both are corrections to shipped
  behaviour of `recipe-migrate`.
- **Asserted cause verified**: confirmed, all read at `bb74904`:
  - Point 1: `skills/recipe-migrate/references/safeguards.md:26` stops "`confirmed` with a `Teach-back` header
    that carries no date, at any version"; lines 36–37 of the same file let exactly that state arise as the
    announced exception of the answer `none`; `skills/recipe-migrate/SKILL.md:175` names the exception.
  - Point 2: `skills/recipe-migrate/references/transforms.md:82` defines the old shape of the id set as "a
    number without a leading zero" (any length); `transforms.md:40` and
    `scripts/check-recipe-requirement-ids.sh:37` (`[1-9][0-9]?`) know one or two digits.
  - Note 3: **unestablished**. By reading, `transforms.md` §`requirements.md` of the 0.2.0 → 0.3.0 step renames
    set members in "prose and HTML comments", and §Earlier migration records applies "after the file's last
    step". Not observed on a file. Package P3 makes the observation.

## Scope

- **In scope**: the three decisions above, in `skills/recipe-migrate/`; the lifecycle version and its history
  row; the run record in `RESULTS.md`; the 005 design artifacts where a statement becomes false.
- **Out of scope**: `scripts/check-recipe-requirement-ids.sh` and the hook (decision 2 leaves them unchanged);
  any change to an artifact format or to the migration target (stays 0.4.0); `recipe-requirements-elicit`
  `validate`; running `recipe-migrate` as an installed skill.

## Route

- **Decision**: direct
- **Rationale**: one coherent outcome (close the two open decisions of one skill), one PR strand, no roadmap
  item.

## Work packages

### P1 — Keep the stop for `confirmed` with `Teach-back: none`, and announce it

- **Problem statement**: the skill can produce a `confirmed` artifact with `Teach-back: none`, and every later
  run stops that slug at the pre-check. Nothing tells the author at the confirmation that this follows, or what
  lifts it.
- **Acceptance criteria**:
  - `safeguards.md` states that the stop on a later run is intended for an artifact this skill itself produced
    with the answer `none`, and names what lifts it (the author sets `State`, through
    `recipe-requirements-elicit`).
  - `SKILL.md` step 4 has the confirmation say, for each slug whose asked `Teach-back` is `none` under
    `State: confirmed`, that a later migration will stop this slug until `State` is set; the step 6 exception and
    the report wording agree with it.
  - No sentence in `skills/recipe-migrate/` describes the `none` exception as passing a later pre-check
    (`grep -rn "Teach-back" skills/recipe-migrate/` read line by line).
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`,
  `skills/recipe-migrate/references/safeguards.md`, `skills/recipe-migrate/references/transforms.md`
  (§0.1.0 → 0.2.0, only if the asked field's text needs the consequence)
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P2 — Narrow the id set to one or two digits

- **Problem statement**: §The id set accepts an old-shape number of any length, §The retired shape and the gate
  know one or two digits. A declared three-digit id would be renamed by the step and count as retired nowhere
  else.
- **Acceptance criteria**:
  - §The id set defines the old shape with the same number length as §The retired shape (one or two digits, no
    leading zero), and names a three-digit row id such as `R-100` among the shapes that stop the slug.
  - The token rule's examples still hold under the narrowed set.
  - `grep -rn "without a leading zero" skills/ scripts/ specs/` shows no remaining definition of any length.
  - `scripts/check-recipe-requirement-ids.sh` is byte-identical to `bb74904`
    (`git diff --quiet bb74904 -- scripts/`).
- **Touched files / artifacts**: `skills/recipe-migrate/references/transforms.md`,
  `skills/recipe-migrate/references/safeguards.md` (row-id row, if it names the shape),
  `skills/recipe-migrate/SKILL.md` (if it names the shape)
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none (dispatched together with P1: same files, independent decisions)

### P3 — Settle the earlier-record note with a fixture, and fix it if it shows

- **Problem statement (hypothesis)**: in a file below 0.3.0, an earlier migration record that pairs two concrete
  ids has its old id renamed by the id set before the pairing rule sees it, leaving a record that says an id was
  renamed to itself.
- **Acceptance criteria**:
  - A fixture outside the repository, built from `git archive 49b02ca^` (0.1.0) or a 0.2.0 copy, carries such a
    record in `requirements.md`; a model context that did not write the text follows `SKILL.md` and the
    references as they stand after P1 and P2 and reports the record's bytes before and after.
  - The hypothesis is recorded as confirmed or refuted with those bytes.
  - If confirmed: `transforms.md` is changed so that the record is handled by one rule with a stated result, and
    the same fixture run again shows that result. If refuted: no change to the rule, the measurement is recorded.
- **Touched files / artifacts**: `skills/recipe-migrate/references/transforms.md` (only if confirmed); the
  measurement goes into P4's record
- **Specialist**: measurement — no matching specialised agent — generalist remediation (an independent
  `general-purpose` context following the skill text on a fixture; no catalog entry names that responsibility);
  fix — `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: P1, P2

### P4 — Version, run record, design artifacts

- **Problem statement**: the changed refusals need a lifecycle version, a recorded run, and design artifacts
  that still say what the skill does.
- **Acceptance criteria**:
  - `skills/VERSION.md` is raised (MINOR: a new refusal for a three-digit declared id; 0.5.0 → 0.6.0) with a
    history row that says no artifact format changed and the migration target stays 0.4.0.
  - `tests/goose-implementation-review/RESULTS.md` records P3's run under "Feature 005" with what was measured
    and what was not run.
  - `specs/005-recipe-lifecycle-skills/` contracts, data model and quickstart carry no statement the change made
    false (`speckit-artifact-sync-reviewer` returns no finding, or each finding is applied).
  - `task ci` is green in the worktree.
- **Touched files / artifacts**: `skills/VERSION.md`, `tests/goose-implementation-review/RESULTS.md`,
  `specs/005-recipe-lifecycle-skills/**`, `CLAUDE.md` / `skills/README.md` only where a statement becomes false
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`; `speckit-artifact-sync-reviewer` (read-only) for
  the 005 sweep
- **Depends on**: P1, P2, P3

## Existing installations / upgrade / rollback

health gate: none (Claude plugin, consumed by version).

| Package | Upgraded state | Update health gate | What a rollback restores and what it can't | Proving check |
|---|---|---|---|---|
| P1 | No artifact changes. A `confirmed` / `Teach-back: none` slug is stopped as under 0.5.0; the confirmation says so beforehand | none (Claude plugin); surfaces read: `project/recipes/<slug>/requirements.md` headers | Restores the 0.5.0 text; nothing persisted changes | P3's fixture run; `drift-tbnone` behaviour of RESULTS Run C is unchanged by reading |
| P2 | A declared three-digit old id now stops the slug before any write, where 0.5.0 renamed it. No artifact in this repository has one (`grep -rnE "R-[1-9][0-9]{2}" project/recipes recipes` to be run in verify) | none; surfaces read: the Id columns of `requirements.md` | Restores the rename; an artifact already migrated under 0.5.0 stays migrated | the grep above; `task ci` |
| P3 | Only if confirmed: the wording of one reworded record changes | none | as P1 | the fixture run |
| P4 | not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path | | | |

## Dependency ordering

(P1 ‖ P2, one dispatch) → P3 measurement → P3 fix (only if confirmed) → P4.

## Risks

- **A narrowed id set stops a slug that migrated before.** Mitigation: verify greps the repository's artifacts
  for a three-digit old id; the history row names the new refusal.
- **P3's measurement is a model following text, not an installed-skill run.** Mitigation: recorded as such in
  `RESULTS.md`, as the earlier runs are; the executor context did not write the text.
- **Published baseline revisions are immutable.** Mitigation: no package touches `baselines/`; verify runs
  `git diff --quiet bb74904 -- baselines/`.
- No security-sensitive path is touched; the diff review runs without a security brief.

## Class guard (decided before the PR)

Defect class: two definitions of one id shape in the same reference disagree. **No mechanical guard is
possible in this change**: one side is prose in `transforms.md`, the other a regular expression, and no check
in the repository reads the prose. The gate script already holds the mechanical side. The PR's `## Class
sweep` records the grep over every statement of the shape's number length and the count repaired; the note
goes to the issue with the summary.

## Open questions

none

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| Gotcha promised a step 4 announcement that step 4 did not make | specialist result (P1) | fixed directly | `SKILL.md:210-211` and `:175-176` at `bb74904` against step 4 at `:150-155` | none |
| A row already `RR-<n>` with a three-digit number: the set's back-derived old form is no old-shape id under the narrowed set, and the text does not say what follows | specialist result (P2) | filed after the green gate — fails (b), needs an owner decision | by reading `transforms.md` §The id set, second paragraph; not run on a file | to be filed |
| Step 6 exception named the `Teach-back` item; the fail is on `State` | diff review @ 26353f9 | fixed directly | `skills/recipe-requirements-elicit/SKILL.md:124-128` against `SKILL.md:180` at `26353f9` | none |
| "a later run stops" where the pre-check only runs below the target | diff review @ 26353f9 | fixed directly | `SKILL.md:124`, `safeguards.md:8-10` against `SKILL.md:158-159`, `:181-182`, `:190` at `26353f9` | none |
| "Step 4 says all of this" overstated | diff review @ 26353f9 | fixed directly | `safeguards.md:44-45` against `SKILL.md:156-160` at `26353f9` | none |
| Zero left undecided by "one or two digits without a leading zero" | diff review @ 26353f9 | fixed directly | `transforms.md:40`, `:82` against `scripts/check-recipe-requirement-ids.sh:37` | none |
| Operation for settling `State` not named | diff review @ 26353f9 | fixed directly | `skills/recipe-requirements-elicit/SKILL.md:98-100`, `:130` | none |
| RESULTS: fixture held only the three lifecycle files | diff review @ 26353f9 | fixed directly | `git ls-tree -r --name-only '49b02ca^'` lists `project/requirements/baseline-drift-check.md`; extracted with `git archive '49b02ca^' project/recipes recipes` | none |
| RESULTS: where the gate ran for the unwritten reading | diff review @ 26353f9 | fixed directly | executor report: run from `after-readingB/` in the run directory | none |
| RESULTS parenthesis attached to Run C instead of this run's fail | diff review @ 46b8db6 | fixed directly | `RESULTS.md:846-848` at `46b8db6` | none |
| `RESULTS.md` "Not released … stays at 0.1.0" | specialist result (P4) | filed after the green gate — fails (b), pre-existing, release-condition wording is the owner's | `RESULTS.md:890` at `26353f9` against `skills/VERSION.md:3` | to be filed |
| `SKILL.md` "Two ids look alike" spells the old shape outside the hook's scope | specialist result (P3) | filed after the green gate — fails (b), hook scope decision | `./scripts/check-recipe-requirement-ids.sh skills/recipe-migrate/SKILL.md` exits 1, also at `bb74904` | to be filed |
| Whether a retracted attempt is an earlier record; whether a record in requirements.md counts for the plan's origin rule | P3 measurement | filed after the green gate — fails (b) | executor counter-check `after-not-a-record/` | to be filed |

## Dispatch log

2026-12-25 P1 dispatched to nolte-claude-dev:claude-plugin-developer — hypothesis confirmed with one precision (the stop comes on the next run that has to migrate the file, not on every run: the pre-check only runs below the target); step 4 announcement, step 6/7 and safeguards paragraph added.
2026-12-25 P2 dispatched to nolte-claude-dev:claude-plugin-developer — hypothesis confirmed; id set narrowed to one or two digits, `R-100` named among the stop shapes; `git diff --quiet bb74904 -- scripts/ .pre-commit-config.yaml` exits 0.
2026-12-25 P3 measurement dispatched to general-purpose (no matching specialised agent — generalist remediation) — hypothesis confirmed on a fixture from `git archive 49b02ca^` with an added record: the 0.2.0 → 0.3.0 rename turned `id renamed R-5 to RR-5` into `id renamed RR-5 to RR-5`; no pair found afterwards, no clause, no report entry; the gate script exits 0 for both readings.
2026-12-25 P3 fix + P4 version dispatched to nolte-claude-dev:claude-plugin-developer — an earlier record is exempt from every step's rename and owned by §Earlier migration records; lifecycle 0.6.0 with its history row. Fixed directly: the recipe bullet that classed an earlier-record line as a host-loaded value. Left: `SKILL.md:207` spells the old shape without the marker, outside the hook's scope, pre-existing at `bb74904`.
2026-12-25 P4 dispatched to nolte-claude-dev:claude-plugin-developer — RESULTS.md Run D/E recorded; three incomplete contract statements (speckit-artifact-sync-reviewer F-1..F-3, nothing false) applied. Left: `RESULTS.md:890` says VERSION.md stays at 0.1.0, false since 0.2.0, not caused by this change.
