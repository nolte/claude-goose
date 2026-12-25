---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "34"
classification: "bug"
secondary-classes: ["docs"]
route: "direct"
status: approved
created: "2026-12-25"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #34 — recipe-migrate: three wording gaps left by the review of #33
- **URL**: https://github.com/nolte/claude-goose/issues/34
- **Labels**: bug, skills
- **Linked items**: #33 (origin of the review), #36 and #38 (later changes to the same text, merged)
- **Prior art checked**: #36 (`3221015`) and #38 (`cd92fbb`) reworded `recipe-migrate` after the
  issue was filed. Established by reading `origin/develop` at `cd92fbb`: none of the three items
  is settled by them (see "Asserted cause verified"). No open PR references #34
  (`gh pr list --search "34 in:body"` returned only the unrelated, merged #22).
- **Working copy**: `/home/nolte/repos/.worktrees/claude-goose/recipe-migrate-wording-gaps`;
  detect=200 (the Taskfile has no `worktree:add` target, `task --list`); created via fallback
  `git worktree add -b fix/recipe-migrate-wording-gaps … origin/develop`; ignore check
  `git check-ignore -q` on this path: ignored=1
- **Requirements gate**: no artefact under `project/requirements/` for this issue. The issue is
  written by the repository owner, names each location by `file:line` and carries its own
  acceptance list. Proceeding without `requirements-elicit` needs the operator's override, asked
  at the single gate.
- **Trust**: body by `nolte` (repository owner, trusted); no comments.

## Classification

- **Primary class**: bug
- **Secondary class(es)**: docs
- **Rationale**: the skill text is the shipped product, and each item lets a literal executor
  of the skill choose between two readings.
- **Asserted cause verified**: confirmed for all three, re-measured at `cd92fbb` (the issue's
  line numbers are at `bb74904` and have moved):
  1. `skills/recipe-migrate/SKILL.md:76-78` lets precondition 3 read the recorded versions of
     every slug; `references/safeguards.md:59-60` creates the run directory "after preconditions
     1 to 3 and before the first artifact is read", and `:61-64` takes the `before/` copy "when
     the file is first read … as precondition 4 reads them" and says every later read is of that
     copy. The listing read is a first read that neither sentence covers.
  2. `references/safeguards.md:73-75` and `SKILL.md:164-165` compare "each file" with its copy.
     A current file has a `before/` copy and no `after/` (`safeguards.md:67-68`); an "already at"
     slug is not a stop, so `safeguards.md:70-72` does not remove its copies. A change to such a
     file stops the whole run.
  3. Creation is stated in `SKILL.md:141-142` (step 2: "created once per run with `mktemp -d`
     outside the working repository"), implied in `SKILL.md:104-105`, and stated in
     `references/safeguards.md:59-60`. Step 2 reads as if the directory were created there,
     although `before/` copies exist since precondition 4.

## Scope

- **In scope**: wording in `skills/recipe-migrate/SKILL.md` and
  `skills/recipe-migrate/references/safeguards.md` for the three items.
- **Out of scope**: any change to what a run does. `skills/VERSION.md` stays at 0.7.0 unless the
  operator chooses the narrowing variant of item 2. `transforms.md` is untouched.

## Route

- **Decision**: direct
- **Rationale**: one coherent outcome, one PR strand, two files, no roadmap item.

## Work packages

### P1 — The listing read of precondition 3

- **Problem statement**: the listing reads artifacts before the run directory exists.
- **Acceptance criteria**: `SKILL.md` precondition 3 and `safeguards.md` §The run directory say
  the same thing: the listing is a read for display only, takes no copy and decides nothing; the
  directory is created before precondition 4 reads the first artifact of a chosen slug, and that
  read is the one that takes the `before/` copy. No sentence still says "before the first
  artifact is read" without that qualification.
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`,
  `skills/recipe-migrate/references/safeguards.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P2 — The comparison before the write

- **Problem statement**: the `cmp` covers files the run does not write.
- **Acceptance criteria** (variant A, recommended — recorded as accepted): `safeguards.md` says
  that the comparison is over every `before/` copy on purpose and why: a current file of a
  migrated slug is an input of what is written (the id set is built from `requirements.md`, the
  paths come from the plan header), and the "already at" line of the report names bytes this run
  read; a stop writes nothing and a second run costs one more reading. `SKILL.md` step 5 agrees.
  No behaviour changes; no version raise.
  (Variant B — narrowing: the copies of an "already at" slug are removed when it is reported, so
  the comparison no longer covers them. A behaviour change; raises `skills/VERSION.md`.)
- **Touched files / artifacts**: `skills/recipe-migrate/references/safeguards.md`,
  `skills/recipe-migrate/SKILL.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P3 — One home for the creation of the run directory

- **Problem statement**: creation is described in step 2 and in `safeguards.md`.
- **Acceptance criteria**: `grep -n "mktemp" skills/recipe-migrate/SKILL.md` returns nothing;
  step 2 names the run directory and points to `references/safeguards.md` for when and how it is
  created; `safeguards.md` is the only place stating it.
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: P1 (same sentences)

## Existing installations / upgrade / rollback

health gate: none (Claude plugin). P1–P3: not applicable — touches no persisted state, consumer
configuration key, invocation name or artifact path (wording only; variant A).

## Dependency ordering

P1 → P3 ; P2 independent. All three touch the same two files, so one dispatch carries them.

## Risks

- A rewording changes behaviour by accident. Mitigation: the independent diff review of
  operation 6 is briefed to check that no stop, read or write changes.
- `specs/005-recipe-lifecycle-skills/` contracts drift from the skill text. Mitigation: the
  corpus grep for "run directory" / `mktemp` found no statement about creation or the comparison
  outside the two files (`data-model.md:38` only names the reference); re-checked after the edit.

## Class guard

Decided before the PR: no mechanical guard can refuse "two prose passages disagree". What the
class leaves behind is P3 itself — one home for the creation rule, so the two places can no
longer drift. Recorded in the PR's `## Class sweep`.

## Open questions

- none. Item 2: the operator chose variant A at the gate (2026-12-25), and approved the requirements-gate override.

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| "first read" in step 2, step 5 and the comparison bullet repeated the P1 gap | specialist result | fixed directly | `grep -n "first read" skills/recipe-migrate/` at `cd92fbb` | none |
| "the comparison before step 5" contradicted "before the first write of step 5" | specialist result | fixed directly | `safeguards.md:65` against `:73` at `cd92fbb` | none |
| The stated reason covered files it does not hold for (a current recipe) | diff review @ `1cbad14` | fixed directly in `d088c4d` | `safeguards.md:80-82` at `1cbad14` against `transforms.md:80,103-105` | none |
| Three wordings for the moment the copy is taken | diff review @ `1cbad14` | fixed directly in `d088c4d` | `SKILL.md:106-107`, `:144-145`, `safeguards.md:63-64` at `1cbad14` | none |
| Step 5 could be read narrowly before; the change settles the wide reading | diff review @ `1cbad14` | accepted under the gate decision (item 2, variant A); stated in the PR | old `SKILL.md:164` "compare each file" after "every file exactly as shown" | none |
| Whether the comparison runs when a run writes nothing is not said | diff review @ `1cbad14` | not fixed: fails (b), needs an owner decision; referenced in Risk / rollout notes | `safeguards.md:75` "Before the first write" against `SKILL.md:115-116` | to be filed by the operator |
| `task ci:prose` alone fails on `.audits/skill-review/` while `task ci` is green | specialist result | not fixed: fails (a); referenced in Risk / rollout notes | `task ci:prose` → 1921 errors in 109 files; `task ci` → exit 0 | to be filed by the operator |
| no findings | diff review @ `d088c4d` (delta and full diff) | — | — | none |

## Dispatch log

2026-12-25 P1, P2, P3 dispatched to nolte-claude-dev:claude-plugin-developer — all three confirmed, none refuted; reworded in `1cbad14`
2026-12-25 review findings 2 and 4 returned to nolte-claude-dev:claude-plugin-developer — fixed in `d088c4d`; `task ci` exit 0 at `d088c4d`
