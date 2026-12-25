---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "37"
classification: "bug"
secondary-classes: ["docs", "infra"]
route: "direct"
status: approved
created: "2026-12-25"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #37 — recipe-migrate: readings left open after #35
- **URL**: https://github.com/nolte/claude-goose/issues/37
- **Labels**: skills
- **Linked items**: #35 (closed), #36 (merged as `3221015`)
- **Prior art checked**: `gh pr list --state all --search "37 in:body"` returns #36, #21 and #15, all merged
  and none addressing these points; no PR is open against `develop`; no `project/features/` or
  `project/roadmap.md` exists.
- **Working copy**: `/home/nolte/repos/.worktrees/claude-goose/issue-37`, branch
  `fix/37-recipe-migrate-open-readings` off `origin/develop` @ `3221015`; detect=200 (the Taskfile has no
  `worktree:add` target); created via fallback `git worktree add -b`; ignore check `git check-ignore -q` on
  this path: ignored=1
- **Trust**: the issue author is `nolte`, the repository owner and operator. The issue has no comments.
- **Requirements gate**: no requirement artefact exists for this issue. **Operator override recorded
  2026-12-25**: the requirements are the issue text plus the five decisions below, given by the operator in
  this run.

## Operator decisions (2026-12-25)

1. **A row already `RR-<n>` with a three-digit number** contributes nothing to the id set: a new-shape row
   contributes its old form only when that form has a number from 1 to 99. The row stays valid, the slug is
   not stopped, nothing is renamed for it.
2. **An earlier migration record is defined widely**: any paragraph or line that says the file or its ids
   were migrated to a lifecycle version, or that this was attempted — also in part, and also when it was
   taken back.
3. **The origin rule reads the plan's comments only.** A record in `requirements.md` does not count for the
   plan; without a record in the plan, the plan's own version applies.
4. **The id hook is widened to `skills/*/SKILL.md`**, and the three lines there that spell the old shape get
   the allow marker.
5. **The release condition gets a dated addendum.** The T037 entry stays as the state of its date and is
   marked as such; below it, today's state: version 0.x as recorded in `skills/VERSION.md`, still not
   released, and a row for `recipe-migrate` with what actually ran.

## Classification

- **Primary class**: bug
- **Secondary class(es)**: docs, infra
- **Rationale**: three places of a shipped skill contract leave a reading open, one of which returns the
  defect #36 fixed; a gate does not cover files of the class it guards; a run record states a false version.
- **Asserted cause verified**: confirmed, all read at `3221015`:
  1. `skills/recipe-migrate/references/transforms.md:81` accepts "already the new one, `RR-<n>`" without a
     bound; `:89-91` has such a row contribute "the old form of that id"; `:82` bounds the old shape to 1–99.
     `skills/recipe-requirements-elicit/SKILL.md:114-117` accepts `RR-<n>` of any length.
  2. `transforms.md:278-282` defines a record as saying the file or its ids "were migrated to a lifecycle
     version"; the example at `:304` quotes the fixture sentence of #36. The counter-check is prior art from
     Run E (`RESULTS.md`), **not re-measured here**; P3 measures it on a different sentence.
  3. `transforms.md:144` reads "the earliest migration record in the plan's comments"; `:282-283` says a
     record without a `from` version gives the origin rule nothing to read, and no passage says what a record
     in `requirements.md` does for the plan.
  4. `.pre-commit-config.yaml:94` scopes the hook to `skills/[^/]+/(templates|references)/`,
     `project/recipes/`, `recipes/`. The script's pattern over `skills/*/SKILL.md` at `3221015` hits three
     lines without the marker: `skills/recipe-migrate/SKILL.md:210`, `skills/recipe-plan/SKILL.md:63`,
     `skills/recipe-implement/SKILL.md:61` (the issue named one; the measurement shows three).
  5. `tests/goose-implementation-review/RESULTS.md:897` says "`skills/VERSION.md` stays at 0.1.0";
     `skills/VERSION.md:3` reads 0.6.0; the table at `:889-895` has no `recipe-migrate` row.

## Scope

- **In scope**: the five decisions; a lifecycle PATCH version with its history row; a fixture run for points
  1 to 3 and its record; the 005 design artifacts and `CLAUDE.md` where a statement becomes false.
- **Out of scope**: `scripts/check-recipe-requirement-ids.sh` (its pattern is unchanged; only the hook's
  `files:` scope moves); any artifact format or the migration target (stays 0.4.0);
  `recipe-requirements-elicit` `validate`; running `recipe-migrate` as an installed skill; the two items #37
  lists "for completeness" as not exercised (the step 4 announcement, a declared three-digit row id) — P3
  may exercise the second if the fixture allows, otherwise they stay recorded as not run.

## Route

- **Decision**: direct
- **Rationale**: one coherent outcome (close the readings #36 left open), one PR strand, no roadmap item.

## Work packages

### P1 — Settle the three readings in `transforms.md`

- **Problem statement**: (1) a new-shape row with a three-digit number has no stated effect on the id set;
  (2) what counts as an earlier migration record rests on an example, and a retracted attempt read as no
  record returns the self-rename; (3) the origin rule does not say whether a record in `requirements.md`
  counts for the plan.
- **Acceptance criteria**:
  - §The id set states that a new-shape row contributes its old form only when that form has a number from 1
    to 99, and that a row with a longer number is valid, contributes nothing and stops nothing.
  - §Earlier migration records defines a record by decision 2, in its own words and not through the example;
    the example no longer is the only place that shows a retracted attempt counts, and it is not the sentence
    the P3 fixture uses.
  - §0.3.0 → 0.4.0 states that only a record in the plan's own comments is read, and that a record in
    `requirements.md` gives the plan's origin nothing.
  - `SKILL.md`, `safeguards.md` and the two contracts under `specs/005-recipe-lifecycle-skills/contracts/`
    carry no statement these three make false (`speckit-artifact-sync-reviewer` in P4).
  - `skills/VERSION.md` is raised to 0.6.1 with a history row: readings settled, no artifact format changed,
    target stays 0.4.0. (PATCH by the file's own semantics: each decision picks one of the readings the text
    already allowed; the specialist may refute that with the semantics' wording.)
- **Touched files / artifacts**: `skills/recipe-migrate/references/transforms.md`,
  `skills/recipe-migrate/SKILL.md`, `skills/recipe-migrate/references/safeguards.md` (only where a statement
  becomes false), `skills/VERSION.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P2 — Widen the id hook to `SKILL.md` and mark the three lines

- **Problem statement**: the gate on old recipe requirement ids does not read a skill's `SKILL.md`, and three
  such files spell the old shape unmarked.
- **Acceptance criteria**:
  - `.pre-commit-config.yaml` `files:` of `recipe-requirement-ids` also matches `skills/<name>/SKILL.md`; the
    hook comment says so.
  - With the widened scope and before the markers, `pre-commit run recipe-requirement-ids --all-files` fails
    on exactly the three lines (the guard is shown to bite); after the markers it passes.
  - `CLAUDE.md:122-123` names the widened scope; `OMISSIONS.md` and the script's header are consistent with
    it (the script says the scope lives on the hook; no change expected there).
  - `git diff --quiet 3221015 -- scripts/` exits 0.
- **Touched files / artifacts**: `.pre-commit-config.yaml`, `skills/recipe-migrate/SKILL.md`,
  `skills/recipe-plan/SKILL.md`, `skills/recipe-implement/SKILL.md`, `CLAUDE.md`
- **Specialist**: the three `SKILL.md` lines — `nolte-claude-dev:claude-plugin-developer`; the hook's
  `files:` line and `CLAUDE.md` — no matching specialised agent — generalist remediation
  (`cicd-pipeline-design` designs and audits pipelines against the CI/CD specs; a one-line scope of an
  existing check is not that responsibility)
- **Depends on**: none (same specialist dispatch as P1 for the `SKILL.md` lines; `recipe-migrate/SKILL.md`
  is touched by both)

### P3 — Fixture run for points 1 to 3

- **Problem statement (hypothesis)**: on the text after P1, an executor that did not write it (a) treats a
  retracted-attempt paragraph, worded differently from the reference's example, as an earlier record and
  rewords it instead of renaming it to itself; (b) leaves a row `RR-100` valid and renames nothing for it;
  (c) derives the plan's origin from the plan's own version when the only earlier record is in
  `requirements.md`.
- **Acceptance criteria**:
  - A fixture outside the repository from `git archive 49b02ca^` (0.1.0), with such a paragraph in
    `requirements.md`, plus a second slug copy at a version below 0.3.0 for the plan and a `requirements.md`
    already at 0.3.0 that carries an `RR-100` row.
  - A fresh executor context (not the one of Runs D and E) follows the text and reports the bytes for (a),
    the id set and what happened to `RR-100` for (b), and the derived origin with its source for (c).
  - Each of (a) to (c) is recorded as confirmed or refuted; a refutation goes back to P1's specialist.
- **Touched files / artifacts**: none in the repository; the measurement goes into P4's record
- **Specialist**: no matching specialised agent — generalist remediation (`general-purpose`, an executor
  following the skill text on a fixture)
- **Depends on**: P1

### P4 — Run record, release-condition addendum, design artifacts

- **Problem statement**: the run needs its record, the release condition states a false version and omits a
  skill, and the 005 design artifacts must still say what the skill does.
- **Acceptance criteria**:
  - `RESULTS.md` records P3's run under "Feature 005" with what was measured and what was not run.
  - "Release condition (T037)": the existing entry is marked as the state of its date, unchanged otherwise;
    a dated addendum below it names the version by reference to `skills/VERSION.md`, says the lifecycle is
    still not released and why, and adds a `recipe-migrate` row that claims only runs `RESULTS.md` records.
  - `grep -rn "stays at 0.1.0" .` shows no statement presented as current.
  - `specs/005-recipe-lifecycle-skills/`: `speckit-artifact-sync-reviewer` returns nothing false; incomplete
    statements are completed.
  - `task ci` is green in the worktree.
- **Touched files / artifacts**: `tests/goose-implementation-review/RESULTS.md`,
  `specs/005-recipe-lifecycle-skills/**`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`; `speckit-artifact-sync-reviewer` (read-only)
- **Depends on**: P1, P2, P3

### P5 — Three further decisions (plan extension, approved by the operator 2026-12-25)

Raised by P1's specialist as needing the owner; the operator asked to settle them in this run and decided:

- **Decision 6. `RR-0` and `RR-01` are not valid row ids.** `recipe-requirements-elicit` `validate` requires a number
  from 1 written without a leading zero, of any length (`RR-100` stays valid). `recipe-migrate` then stops
  such a file at the pre-check as a row-id fail. A new refusal in a second skill: the lifecycle version is
  **0.7.0** (MINOR), replacing the 0.6.1 of P1.
- **Decision 7. The old form of a long new-shape row id, left in a file below 0.3.0, is named in the report.** Content
  unchanged; the report lists each such line and says no gate reads it.
- **Decision 8. An earliest plan record without a `from` gives the origin rule nothing, whatever later records say**:
  the plan's own version applies, as the text already has it for a single record without `from`.

- **Decision 9 (operator, 2026-12-25). A current `requirements.md` with `RR-0` or `RR-01` stops the slug**
  where the id set is built for a plan or recipe below 0.3.0. Confirms what P5's specialist derived.
- **Decision 10 (operator, 2026-12-25). The pair rule stays the same for every record.** Step 4 additionally
  points out a reworded record that describes an attempt or a retraction, so that the author can put the
  sentence right afterwards.

- **Acceptance criteria**: the `validate` checklist item states the bound; `recipe-requirements-elicit`'s
  template and the contracts agree; `transforms.md` §The id set no longer leaves `RR-0`/`RR-01` to
  `validate` undecided and the safeguards table still sorts the fail; §What a run leaves (and step 7) name
  the unrenamed old form; §0.3.0 → 0.4.0 item 1 states decision 8; `skills/VERSION.md` reads 0.7.0 with one
  history row for the whole change (no 0.6.1 row left as if it had shipped).
- **Touched files / artifacts**: `skills/recipe-requirements-elicit/SKILL.md` (and its template only if it
  states the id shape), `skills/recipe-migrate/**`, `skills/VERSION.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: P3's measurement (so the measured text is not moved under the executor); P4 follows P5.

## Existing installations / upgrade / rollback

health gate: none (Claude plugin, consumed by version).

| Package | Upgraded state | Update health gate | What a rollback restores and what it can't | Proving check |
|---|---|---|---|---|
| P1 | No artifact changes. A slug with an `RR-<n>` row of three digits migrates as before for its other rows; a retracted-attempt paragraph is reworded, not renamed | none (Claude plugin); surfaces read: `project/recipes/<slug>/requirements.md` rows and comments, `plan.md` comments | Restores the 0.6.0 text; an artifact migrated meanwhile stays migrated | P3's fixture run |
| P2 | not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path (a repository-local gate) | | | |
| P3 | not applicable — writes nothing in the repository | | | |
| P4 | not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path | | | |

## Dependency ordering

(P1 ‖ P2) → P3 → P5 → P4.

## Risks

- **The wide record definition catches prose that only mentions a migration.** Mitigation: the definition
  requires that the paragraph says a migration of this file or its ids happened or was attempted; P3 puts a
  sentence of that kind through it; the rewording is shown in the diff the author approves.
- **The wide definition feeds the origin rule a `from` version of a retracted attempt.** Mitigation: P1
  checks that a `from` version of such a record is still the version the plan was produced at, or says in the
  rule what is read; the diff review is briefed on it.
- **P2 changes a gate definition.** `.pre-commit-config.yaml` is the single definition of every check (CI
  runs `task ci` only). Mitigation: the change widens a `files:` scope and removes nothing; the guard is
  shown to fail before the markers; the diff review is briefed on the gate; no workflow file is touched.
- **Published baseline revisions are immutable.** Mitigation: verify runs
  `git diff --quiet 3221015 -- baselines/`.
- **P3 is a model following text.** Mitigation: recorded as such; a fresh executor adds a second executor to
  the evidence of #36.

## Class guard (decided before the PR)

Defect class of point 4: a file that states lifecycle rules spells the old id shape outside the gate. **The
guard is the widened hook itself** (P2), which enumerates the class by role (`skills/<name>/SKILL.md`), not
the three sites. The PR's `## Class sweep` records the predicate (the script's pattern over the widened
scope), hits and repaired. Points 1 to 3 are readings of prose; no mechanical guard reads that prose, as
recorded for #35.

## Open questions

none

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|

## Dispatch log

2026-12-25 P2 hook scope and `CLAUDE.md` — no matching specialised agent — generalist remediation. With the widened `files:` and before the markers, `pre-commit run recipe-requirement-ids --all-files` failed on exactly `skills/recipe-migrate/SKILL.md:210`, `skills/recipe-implement/SKILL.md:61`, `skills/recipe-plan/SKILL.md:63`; 14 tracked files are in scope.
2026-12-25 P1 and the P2 markers dispatched to nolte-claude-dev:claude-plugin-developer — readings 1 and 2 confirmed; reading 3 partly refuted (the base text already said "in the plan's comments"; missing was what a record elsewhere does). Lifecycle 0.6.1. Hook passes after the markers. Fixed directly: the `recipe-migrate` gotcha and the "three digits whatever its first digit" sentence, both made false for `RR-100` by decision 1. Reported for the owner: validity of `RR-0`/`RR-01`; an unreported `R-100` left in a plan below 0.3.0; earliest record without `from` followed by one with.
2026-12-25 P3 dispatched to general-purpose (no matching specialised agent — generalist remediation), a fresh executor — (a), (b), (c) confirmed on the text at `5f59b43`; both slugs migrated, none stopped (Run F).
2026-12-25 P5 and P4 dispatched to nolte-claude-dev:claude-plugin-developer — decisions 6 to 8 applied, lifecycle 0.7.0 (one history row, 0.6.1 never shipped), Run F and the release-condition addendum recorded, contracts and data model completed. Derived, for the owner to confirm: a current `requirements.md` with `RR-0`/`RR-01` stops the slug where the id set is built for a plan or recipe below 0.3.0.
2026-12-25 Diff review round 1 at `f9d5de2` by general-purpose (read-only, did not produce the change) — 0 blocking, 8 non-blocking; hook regex verified (old scope 9 files, new 14, none dropped). Seven fixed by nolte-claude-dev:claude-plugin-developer together with decision 10; one (a `from`-less earliest plan record yields the plan's own version as a lasting origin) is a consequence of decisions 2 and 8 and is reported to the owner.
2026-12-25 Diff review round 2 at `11058c9` — 0 blocking; all six round-1 findings resolved; 3 new non-blocking. N1 (criterion for the step-4 pointer) and N3 (the pointer recorded as new output) fixed by nolte-claude-dev:claude-plugin-developer; N2 (an announced rename is no record) follows decision 2 and is reported to the owner.
