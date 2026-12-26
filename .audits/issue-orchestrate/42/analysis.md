---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "42"
classification: "bug"
secondary-classes: []
route: "direct"
status: approved
created: "2026-12-26"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #42 — Recipe hooks pass vacuously when their files: pattern matches nothing
- **URL**: https://github.com/nolte/claude-goose/issues/42
- **Labels**: bug, cicd
- **Linked items**: found by the diff review of #41 (merged as #43); no open pull request references it
- **Prior art checked**: `OMISSIONS.md:403-425` (the skip measured in a foreign repository and
  recorded as harmless), `specs/003-cicd-release-pipeline/tasks.md:154` (the same measurement),
  `specs/003-cicd-release-pipeline/contracts/static-gate.md:38-40` (rule 1). No requirement artefact
  under `project/requirements/` covers the issue.
- **Working copy**: `~/repos/.worktrees/claude-goose/recipe-hooks-vacuous-pass` on
  `fix/recipe-hooks-vacuous-pass` off `origin/develop` @ `b3de11e`; detect=200; created via fallback
  `git worktree add -b`; ignore check `git check-ignore -q` on this path: ignored=1

## Classification

- **Primary class**: bug
- **Secondary class(es)**: none
- **Rationale**: a shipped check can pass without checking anything, against rule 1 of the gate contract.
- **Asserted cause verified**: confirmed. `pre-commit run recipe-schema --files CLAUDE.md` prints
  `recipe schema class...(no files to check)Skipped` and exits 0 (measured at `b3de11e`). Both hooks
  select by `files:` at `.pre-commit-config.yaml:56,64`; the pattern selects two tracked files today
  (`process/goose-implementation-review/recipe.yaml`, `recipes/baseline-drift-check/recipe.yaml`).
- **Requirements**: no artefact meets `τ_high`; the issue carries one testable acceptance criterion
  written by the repository owner. Operator override requested at the single gate.

## Scope

- **In scope**
  - The two recipe hooks fail when no tracked file matches the recipe pattern, with a message
    naming the pattern, decided in the hook's script.
  - `scripts/check-recipe-parse.sh:22` honours the exit code of `goose` (side finding 1,
    reproduced, same script, same class).
  - A class guard: pre-commit's built-in `check-hooks-apply` meta hook.
  - The statements this makes false: `OMISSIONS.md:403-425`, and the gate description in `CLAUDE.md`.
- **Out of scope**, filed as one follow-up issue after the gate is green
  - `.github/workflows/static-gate.yml:85-86` calls `pre-commit run` directly while
    `static-gate.md:18` and `CLAUDE.md` say CI calls `task ci`. Repairing it changes how CI is
    invoked, which is a decision beyond this defect.
  - "seven classes" in `static-gate.md:21` and five other places under `specs/003-*` against eleven
    configured. Partly a dated record (`OMISSIONS.md:495` is headed 2026-07-31), so each site needs
    a reading, not a replace.

## Route

- **Decision**: direct
- **Rationale**: one outcome (no recipe check can pass unchecked), one pull request, no roadmap item.

## Work packages

### P1 — The recipe hooks fail on an empty selection and on a failing parser

- **Problem statement**: `recipe-schema` and `recipe-parse` skip with exit 0 when `files:` matches
  nothing; `check-recipe-parse.sh` passes when `goose` fails without printing a line starting
  `Error:`.
- **Constraints**
  - The check counts recipes in the *tracked tree*, not in the filenames pre-commit passes. With
    `always_run: true` and passed filenames, an ordinary commit that touches no recipe would pass an
    empty list and fail.
  - The pattern is stated once and the failure message prints it.
  - `check-recipe-schema.sh <file>` and `check-recipe-parse.sh <file>` keep their one-path interface.
  - Nothing in `Taskfile.yml` decides the verdict.
- **Acceptance criteria**
  1. In a clone with every matching file removed, `pre-commit run recipe-schema --all-files`,
     `pre-commit run recipe-parse --hook-stage manual --all-files`, `task ci:recipe-schema` and
     `task ci:recipe-parse` each exit non-zero and print the pattern.
  2. In the same clone, a commit-stage run with no recipe staged fails too; in the unchanged tree a
     commit-stage run with no recipe staged passes.
  3. With a `goose` on `PATH` that prints no `Error:` line and exits 101,
     `scripts/check-recipe-parse.sh <recipe>` exits non-zero (today: `recipe parse: ok`, exit 0).
  4. Both tracked recipes still pass both classes; a recipe missing `description` still fails both.
  5. `task ci` is green in the worktree.
- **Touched files / artifacts**: `.pre-commit-config.yaml`, `scripts/check-recipe-parse.sh`,
  `scripts/check-recipe-schema.sh`, at most one new helper under `scripts/`
- **Specialist**: `nolte-engineering:fullstack-developer`
- **Depends on**: none

### P2 — Class guard and the statements the fix makes false

- **Problem statement**: every hook selecting by `files:` has the same failure shape; the
  portability record describes the skip as harmless.
- **Acceptance criteria**
  1. `.pre-commit-config.yaml` carries `repo: meta` / `check-hooks-apply`; it passes on the tree and
     fails in a clone where a hook's pattern matches nothing (measured in a throwaway clone:
     `recipe-schema does not apply to this repository`, exit 1).
  2. The sweep over every local hook is recorded with its predicate: which hooks select by `files:`,
     which are `always_run`, and which of them the guard covers.
  3. `OMISSIONS.md` records, dated, that the foreign-repository skip of 2026-08-01 is now a failure
     and what a consumer without recipes does; the old passage is not rewritten into a claim it
     never measured. `CLAUDE.md` describes the guard without changing the count of check classes.
  4. `grep -rn "skips rather than failing\|no files matched\|matches nothing"` over the tree leaves
     no present-tense statement that contradicts the new behaviour outside `specs/` records.
- **Touched files / artifacts**: `.pre-commit-config.yaml`, `OMISSIONS.md`, `CLAUDE.md`
- **Specialist**: `nolte-engineering:fullstack-developer` (same dispatch as P1; one file is shared)
- **Depends on**: P1

## Existing installations / upgrade / rollback

not applicable — the repository ships no deployable artefact (Claude plugin, Markdown and YAML). P1
and P2 touch no persisted state, consumer configuration key, invocation name or artifact path.

## Dependency ordering

P1 → P2, one dispatch.

## Risks

- **A consumer who copied the gate into a repository without recipes now gets a red gate** where it
  skipped before. That is what the issue asks for; `OMISSIONS.md` says so and names the repair
  (remove the two hooks).
- **`check-hooks-apply` runs in the shared CI job**, which this repository does not own. It is a
  built-in of the pinned pre-commit, needs no tool, and passed on the current tree.
- **`|| true` at `check-recipe-parse.sh:22` may have been deliberate.** Measured with goose 1.45.0:
  exit 0 on a valid recipe, exit 1 on three kinds of rejected recipe. The specialist re-measures on
  both tracked recipes before removing it.

## Open questions

none

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| `goose` exit code discarded at `scripts/check-recipe-parse.sh:22` | issue #42 side note | fix directly (P1) | fake `goose` exiting 101 without `Error:` → `recipe parse: ok`, exit 0 | none |
| CI calls `pre-commit run`, contract says `task ci` | issue #42 side note | to file | `.github/workflows/static-gate.yml:85-86` vs `static-gate.md:18` | pending |
| "seven classes" against eleven configured | issue #42 side note | to file | `static-gate.md:21`, `CLAUDE.md:120` | pending |
| `check-prose.sh` passes with nothing linted (vale reads empty stdin) | specialist result | fixed directly | clone with Markdown only under excluded trees: `0 errors ... in stdin`, Passed; after: Failed | none |
| `check_internal_links.py` passes with no file read | specialist result | fixed directly | `internal links: ok (0 checked)`, exit 0; after: exit 1 | none |
| no blocking finding | diff review @ 075a9ea555d4f45c9326d9e23fb34e4cfdf692ce | none | stat: 8 files, 251 insertions, 14 deletions | none |
| pattern branch `(bindings/goose/)?` matches no tracked file; the check asks for one match, not one per branch | diff review @ 075a9ea | dismissed: beyond the acceptance (zero matches); noted in the PR | `git ls-files process/goose-implementation-review/bindings` lists no recipe.yaml | none |
| `check-every-recipe.sh` run from a subdirectory reports "no tracked file matches" | diff review @ 075a9ea | dismissed: fails closed, pre-commit always runs it from the root | `cd scripts && ./check-every-recipe.sh ./check-recipe-schema.sh` exits 1 | none |
| `mapfile -d ''` needs bash 4.4 | diff review @ 075a9ea | dismissed: not reproduced, `check-prose.sh` already uses mapfile | none | none |
| every commit now checks every recipe | diff review @ 075a9ea | dismissed: intended | none | none |

## Dispatch log

2026-12-26 P1+P2 dispatched to nolte-engineering:fullstack-developer — implemented, `task ci` exit 0, two sibling scripts fixed
2026-12-26 diff review by general-purpose (read-only) @ 075a9ea — no blocking finding
