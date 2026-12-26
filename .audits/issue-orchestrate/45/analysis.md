---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "45"
classification: "docs"
secondary-classes: []
route: "direct"
status: approved
created: "2026-12-26"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #45 — Static-gate contract and CLAUDE.md describe a CI invocation and a class count that no longer hold
- **URL**: https://github.com/nolte/claude-goose/issues/45
- **Labels**: docs, cicd
- **Linked items**: left over from #42 / #44; no open pull request
- **Prior art checked**: #44 (merged as `9088798`), `OMISSIONS.md`, `specs/003-cicd-release-pipeline/`
- **Working copy**: `~/repos/.worktrees/claude-goose/static-gate-contract-drift` on
  `docs/static-gate-contract-drift` off `origin/develop` @ `9088798`; detect=200; created via
  fallback `git worktree add -b`; ignore check `git check-ignore -q` on this path: ignored=1

## Classification

- **Primary class**: docs
- **Secondary class(es)**: none
- **Rationale**: the checks behave as intended; three documents describe them wrongly.
- **Asserted cause verified**: confirmed, and wider than the issue says.
  - No job calls `task`. `.github/workflows/static-gate.yml:31` uses
    `nolte/gh-plumbing/.github/workflows/reusable-pre-commit.yaml@v3.0.0`, which runs `pre-commit`
    on the consumer's `.pre-commit-config.yaml`; lines 85-86 call `pre-commit run` by hook id.
  - The claim stands in three places, not two: `CLAUDE.md:111` and `:114` ("the workflow invokes
    the Taskfile"), `Taskfile.yml:4`, `specs/003-cicd-release-pipeline/contracts/static-gate.md:10,18`.
  - Eleven classes: `.pre-commit-config.yaml` holds 15 hooks, of which `check-hooks-apply` guards
    the hooks, three form the format class and two the YAML class. "Nine of the eleven" in
    `static-gate.yml:25` and `.github/settings.yml:46` is right (nine default-stage classes).
  - Present-tense "seven": `static-gate.md:21,54`, `quickstart.md:18,59`, `data-model.md:45`.
    Dated records, left as measured: `OMISSIONS.md:512,668`, `tasks.md:74,97`.
- **Requirements**: no artefact meets `τ_high`; the issue carries two acceptance criteria written by
  the repository owner. Operator override requested at the single gate.

## Scope

- **In scope**: the statements above say what CI does and count eleven; the contract's class table
  lists all eleven with an entry point each.
- **Decision taken at the gate**: describe what CI does, rather than route CI through `task`. The
  shared job comes from the pinned upstream workflow and cannot call this repository's Taskfile, so
  only the tooled job could change, at the price of installing `task` on the runner.
- **Small finding, fixed in the same change**: four classes have no `ci:<class>` target
  (`recipe-requirement-ids`, `binding-render`, `portability`, `manifest-integrity`), while the
  contract promises one per class (`static-gate.md:15`); and `ci:links` calls the script instead of
  its hook (`Taskfile.yml:73`), unlike every target #43 changed.
- **Out of scope**: the workflow files; dated records; `baselines/`, `.specify/`.

## Route

- **Decision**: direct
- **Rationale**: one outcome, one pull request, no roadmap item.

## Work packages

### P1 — Find every statement in `specs/003-cicd-release-pipeline/` the current gate makes false

- **Problem statement**: the issue lists the sites someone noticed; the feature's design artifacts
  were written for seven classes and one entry point.
- **Acceptance criteria**: a list of `file:line`, the contradicting source `file:line`, and a
  replacement text, covering at least the five sites above; each dated record is named as such and
  left alone.
- **Touched files / artifacts**: none (read-only)
- **Specialist**: `speckit-artifact-sync-reviewer`
- **Depends on**: none

### P2 — Correct the statements and add the missing entry points

- **Acceptance criteria**
  1. `grep -rn "task ci\b"` over the tree (outside `.git`) shows no present-tense statement that CI
     calls or runs `task ci`, or that a workflow invokes the Taskfile.
  2. Every present-tense count of check classes equals eleven; `OMISSIONS.md:512,668` and
     `tasks.md:74,97` are byte-identical to `origin/develop`.
  3. The contract's class table has eleven rows, each naming a `task ci:<class>` target that exists
     and delegates to its hook; each new target exits 0 on the tree.
  4. `task ci` is green.
- **Touched files / artifacts**: `CLAUDE.md`, `Taskfile.yml`,
  `specs/003-cicd-release-pipeline/contracts/static-gate.md`, `quickstart.md`, `data-model.md`,
  plus whatever P1 names in that directory
- **Specialist**: `nolte-engineering:fullstack-developer`
- **Depends on**: P1

## Existing installations / upgrade / rollback

not applicable — the repository ships no deployable artefact (Claude plugin, Markdown and YAML).
P2 adds `task` target names and removes none.

## Dependency ordering

P1 → P2

## Risks

- **A corrected sentence can weaken the rule it carried.** "Never define a check inline in a
  workflow" stays; only the description of who invokes what changes.
- **`specs/003-*` is a design record of a shipped feature.** Present-tense contract statements are
  corrected; task records and dated measurements are not.

## Open questions

none

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| four classes without a `ci:<class>` target; `ci:links` bypasses its hook | acquire | fix directly (P2) | `grep -n "^  ci" Taskfile.yml` lists nine targets; `Taskfile.yml:73` | none |
| `Taskfile.yml:4` repeats the `task ci` claim | acquire | fix directly (P2) | `Taskfile.yml:4` | none |

## Dispatch log
