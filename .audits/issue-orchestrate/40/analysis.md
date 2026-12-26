---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "40"
classification: "bug"
secondary-classes: ["docs"]
route: "direct"
status: approved
created: "2026-12-26"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #40 — recipe-migrate: the text does not say whether the comparison runs when a run writes nothing
- **URL**: https://github.com/nolte/claude-goose/issues/40
- **Labels**: bug, skills
- **Linked items**: left open by the diff review of #39; no open pull request
- **Prior art checked**: #33, #36, #38, #39 (each settled readings of this skill by an owner
  decision recorded in `skills/VERSION.md`); `tests/goose-implementation-review/RESULTS.md:757`
  (an "already current" run: "nothing written"); no requirement artefact covers the issue
- **Working copy**: `~/repos/.worktrees/claude-goose/migrate-comparison-no-write` on
  `fix/migrate-comparison-no-write` off `origin/develop` @ `5748137`; detect=200; created via
  fallback `git worktree add -b`; ignore check `git check-ignore -q` on this path: ignored=1

## Classification

- **Primary class**: bug
- **Secondary class(es)**: docs
- **Rationale**: a shipped skill's text allows two behaviours for the same input.
- **Asserted cause verified**: confirmed by reading at `5748137`; `skills/recipe-migrate/` is
  unchanged since `b67f6c6`, so the issue's line numbers hold.
  - `SKILL.md:166-168` and `references/safeguards.md:66-68,75-77` tie the comparison to "the first
    write of step 5". A run in which every slug is "already at <version>" or stopped has no write.
  - `safeguards.md:78-83` gives as a reason for comparing the files of an "already at" slug that
    the report line "names the version this run read in those bytes", and calls that intended.
    That reason does not depend on a write.
  - `SKILL.md:116` ("write nothing, and go to the next slug"), `:104-105` ("steps 3 to 7 take the
    slugs not stopped together") and `:153-165` do not say what steps 3 to 6 do when no file has an
    `after/` copy: step 4 would show no diff and still ask "write all of them, or none".
- **Requirements**: no artefact meets `τ_high`; the issue states its acceptance and names the
  decision it needs. The decision is the owner's and is taken at the single gate.

## Scope

- **In scope**: one stated rule for a run that writes nothing — whether the comparison runs, and
  which of steps 3 to 6 are reached — in `SKILL.md` and `references/safeguards.md`, with the reason
  sentence made consistent with it; `skills/VERSION.md` per the decision.
- **Out of scope**: any other reading of the skill; a recorded run of the installed skill.

## Route

- **Decision**: direct
- **Rationale**: one outcome, one pull request, no roadmap item.

## Work packages

### P1 — State what a run that writes nothing does

- **Problem statement**: see "Asserted cause verified".
- **Decision (owner, 2026-12-26, at the gate): B.** Alternatives shown: B — the comparison also runs before a report that writes
  nothing; or A — it runs only when the run writes.
- **Acceptance criteria**
  1. `SKILL.md` and `safeguards.md` state the same rule, each once, and name the moment of the
     comparison for both kinds of run. No sentence is left that places it only "before the first
     write" if B holds; under A the reason at `safeguards.md:82-83` no longer claims more than a
     writing run delivers.
  2. The text says which of steps 3 to 6 a run without any `after/` copy reaches, and that step 4
     asks no question then.
  3. Under B: the stop names the file, writes nothing, and the report is not given; the Output
     section covers that end. `skills/VERSION.md` is raised to 0.8.0 with a history row in the
     style of the earlier ones (a new stop for input the previous version mishandled). Under A:
     0.7.1, wording only.
  4. `git grep -n -E "first write" -- skills/recipe-migrate/` shows no hit that contradicts the rule.
  5. `task ci` green.
- **Touched files / artifacts**: `skills/recipe-migrate/SKILL.md`,
  `skills/recipe-migrate/references/safeguards.md`, `skills/VERSION.md`
- **Specialist**: `nolte-claude-dev:claude-plugin-developer`
- **Depends on**: none

### P2 — Check the design artifacts of feature 005 against the changed skill

- **Acceptance criteria**: every statement in `specs/005-recipe-lifecycle-skills/` (contracts, data
  model, quickstart, research) the change makes false is listed with `file:line` and a replacement,
  or the sweep reports none; replacements are applied by P1's specialist.
- **Touched files / artifacts**: `specs/005-recipe-lifecycle-skills/contracts/skill-interfaces.md`
  at most
- **Specialist**: `speckit-artifact-sync-reviewer`
- **Depends on**: P1

## Existing installations / upgrade / rollback

health gate: none (Claude plugin). State surfaces read by an installed version: none persisted —
the skill is not resumable and its run directory is temporary. No artifact format, invocation name
or configuration key changes; `references/transforms.md` gains no step and the migration target
stays 0.4.0.

| Package | Upgraded state | Update health gate | What a rollback restores and what it can't | Proving check |
|---|---|---|---|---|
| P1 | under B a run that writes nothing can now end in a stop naming a changed file | none (Claude plugin) | the previous text; nothing persisted to restore | `git diff` shows no change under `references/transforms.md` |

## Dependency ordering

P1 → P2

## Risks

- **Each earlier fix of this skill opened the next reading.** The brief asks for the rule in one
  home with a pointer from the other file, as #39 did for the run directory.
- **No run shows the new behaviour.** The change is text for an executing model; like #39 the pull
  request says that no run was made, rather than implying one.

## Open questions

- The decision A or B (asked at the gate).

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| three derivations beyond decision B: no comparison on "none"; slugs stopped before stay named on a comparison stop; `## Output` lists that stop also for writing runs | specialist result | kept, reported to the owner in the PR | `safeguards.md` §The run directory, `SKILL.md` §Output | none |
| `skill-interfaces.md:90,123-125` tie the stop to the write and omit the run's end | P2 `speckit-artifact-sync-reviewer` | fixed directly | its `file:line` list | none |
| `safeguards.md` "a slug reported already at"; step 4 unconditional; doubled clause in the 0.8.0 row | diff review @ 61cf99e6aa8ec440317516e1ca84d9c5e566875c | fixed directly | reviewer's `file:line` list | none |
| "Each file is compared" too wide in the contract | diff review @ a271f32257bceaba60e3fcd472ff62748e45bf16 | fixed directly | `safeguards.md` "copy left" | none |
| no findings | diff review @ 2e66de8fda2eed7819ffd017ae772cca60b4aa1d | none | stat: 5 files, 192 insertions, 42 deletions | none |
| open: whether every changed file is named or the first difference ends the comparison | specialist result | not decided: owner decision, reported in the PR | `safeguards.md` "name the file" | none |

## Dispatch log

2026-12-26 P1 dispatched to nolte-claude-dev:claude-plugin-developer — implemented in three rounds, task ci exit 0, skill not run
2026-12-26 P2 dispatched to speckit-artifact-sync-reviewer — three findings in skill-interfaces.md, applied
2026-12-26 diff review by general-purpose (read-only) @ 2e66de8 — eight runs walked, no blocking finding
