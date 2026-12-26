---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "30"
classification: "infra"
secondary-classes: ["bug"]
route: "direct"
status: approved
created: "2026-12-26"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #30 — Release chain: publish and propagation runs red on develop since 2026-08-01
- **URL**: https://github.com/nolte/claude-goose/issues/30
- **Labels**: cicd, release
- **Linked items**: none
- **Prior art checked**: `OMISSIONS.md:156-280` (propagation records of 2026-08-01/02), no open PR
- **Working copy**: `$HOME/repos/.worktrees/claude-goose/release-chain-red`; detect=200; created via fallback `git worktree add -b`; ignore check `git check-ignore -q` on this path: ignored=1

## Classification

- **Primary class**: infra
- **Secondary class(es)**: bug
- **Rationale**: two CI lanes are red on `develop`; handed to `workflow-health-triage`, whose first measured result is a defect in this repository's own configuration.
- **Asserted cause verified**: the issue asserts none for `@v3.0.0` and asks for a dry run first. Measured:
  - **established** — both red runs (30699050234 at `cb4cf07`, 30718092939 at `efae849`) ran against `@v1.1.26` (`git show <sha>:.github/workflows/release-publish.yml:55`); their logs have expired (`gh run view --log-failed` returns only the log URL).
  - **established** — dry run 51965651097 of `release-publish.yml` (tag `v0.1.1`, `develop` @ `5ffb984`, `@v3.0.0`) fails in `Align version-bearing files (primary path)` with `KeyError: 'version'`. The step before it prints `Detected project type: claude-plugin (2 version-bearing file(s))`: the shared workflow infers `.claude-plugin/plugin.json` → `version` and `.claude-plugin/marketplace.json` → `metadata.version` from the presence of `.claude-plugin/plugin.json`, and neither key exists here (deliberately: `CLAUDE.md`, `OMISSIONS.md:397-401`, `FR-025`).
  - **established** — the dry run wrote nothing: `origin/develop` still `5ffb984`, `v0.1.1` still a draft targeting `develop`.
  - **established** — the shared workflow reads `.github/release-automation.yml` first and takes `version_bearing_files` from it (`reusable-release-publish.yml@v3.0.0:378-395`); an empty list gives `count=0`, which skips the align and verify steps (`:463,510,674`). The file does not exist here.
  - **established** — `reusable-release-cd-refresh-master.yml@v3.0.0` no longer only calls `POST /merges`: it reads the target's protection, then pushes a fast-forward with the App token when the target is an ancestor. `origin/main` is `784c1e1`; `v0.1.0` is `cb4cf07`.
  - **unestablished** — whether the steps after the align step (release-notes Vale check, documentation freshness) pass for `v0.1.1`. Settled by a second dry run once P1 is on `develop`; the workflow checks out `develop`, so it cannot be measured from a branch.
  - **unestablished** — whether the propagation succeeds under `@v3.0.0`. `v0.1.0` adds six workflow files that `main` lacks (`git diff --stat origin/main v0.1.0 -- .github/workflows`), so a push needs the App's `workflows` permission, which could not be read with the operator's token (`GET /user/installations` → 403). Settled only by dispatching the propagation, which writes `main`.

## Scope

- **In scope**: make the publish dry run green by declaring that this repository has no version-bearing files; record the measurements in `OMISSIONS.md`; re-dispatch the dry run; dispatch the propagation for `v0.1.0` and classify its result; correct the `OMISSIONS.md` records the results supersede.
- **Out of scope**: publishing `v0.1.1` for real; any change to the ruleset or to the App's permissions (operator, outside the repository); any copy of shared logic. A cause in `nolte/gh-plumbing` is reported there, not patched here.

## Route

- **Decision**: direct
- **Rationale**: one outcome (the release chain's latest `develop` runs are green or their state is recorded), no roadmap item. The strand can need a second small PR when the second dry run or the propagation shows a further cause inside this repository.

## Work packages

### P1 — Declare that the repository has no version-bearing files

- **Problem statement**: under `@v3.0.0` the publish infers two version-bearing files from the plugin manifest and fails on the missing `version` key.
- **Acceptance criteria**: `.github/release-automation.yml` exists with `version_bearing_files: []` and a comment naming `FR-025` and why the inference is wrong here; `OMISSIONS.md` §"Version-bearing files" says that the declaration is now a file the shared workflow reads, with the dry-run measurement and its date; `CLAUDE.md` mentions the file where it says `plugin.json` has no `version`; `task ci` exits 0.
- **Touched files / artifacts**: `.github/release-automation.yml`, `OMISSIONS.md`, `CLAUDE.md`
- **Specialist**: nolte-engineering:fullstack-developer
- **Depends on**: none

### P2 — Measure the chain on develop and record the result

- **Problem statement**: neither workflow has a run under `@v3.0.0` that reaches its end.
- **Acceptance criteria**: after P1 is merged, a dry run of `release-publish.yml` for `v0.1.1` is green, or its failure is classified; a run of `release-cd-refresh-master.yml` for `v0.1.0` is green and `origin/main` is `cb4cf07`, or its failure is classified and `OMISSIONS.md` states why `main` does not receive the release; the superseded `OMISSIONS.md` passages (`:184-280`) carry a dated correction.
- **Touched files / artifacts**: `OMISSIONS.md` (second PR, only when a result changes a record)
- **Specialist**: orchestrator dispatches the runs (`workflow-health-triage`); record edits by nolte-engineering:fullstack-developer
- **Depends on**: P1 merged

## Existing installations / upgrade / rollback

health gate: none (Claude plugin). P1: not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path; the new file is read only by the release workflow.

## Dependency ordering

P1 → merge → P2

## Risks

- The propagation writes `main` (fast-forward `784c1e1` → `cb4cf07`). That is the workflow's purpose and what the issue's acceptance asks for; it is dispatched only with the operator's explicit approval at the gate.
- A second dry run can fail on the release notes of the `v0.1.1` draft; the draft body is release content and is not edited by this run without asking.
- `.github/` is a security-sensitive path: the diff review is briefed for security.

## Open questions

- none. The owner approved the plan and the propagation for `v0.1.0` at the gate on 2026-12-26; requirements gate: operator override.

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| propagation run 51968675142 refused: App lacks `workflows` permission; `main` unchanged | workflow-health-triage (class `infra`) | recorded in `OMISSIONS.md`; operator action outside the repository | run log, `REJECTION:` line | #30 stays open |
| "It has not run at that version" false after the propagation run | diff review @ 2bbc63f4ac2bec1cde81045a26f893f25d405879 (blocking) | fixed directly | `OMISSIONS.md` | none |
| N1 warning understated, N2 cascade gate omitted, N4 stale citation | diff review @ 2bbc63f | fixed directly | reviewer's `file:line` list | none |
| N3 `specs/003-cicd-release-pipeline/tasks.md:127,173` | diff review @ 2bbc63f | dismissed: dated task records | - | none |
| scope of the grant unstated; run dates; "same six files" inferred | diff review @ b0f74b59fd25ae55ca6d9845e241362b6ab7fa77 | fixed directly | `OMISSIONS.md` | none |
| no findings | diff review @ f2f087a1a6eee1f99667f3fe3871d7434d548d36 | none | stat: 9 files, 268 insertions, 30 deletions | none |
| shared workflow's refusal message blames the `pull_request` rule although the remote names the `workflows` permission | specialist result | not filed: upstream (`nolte/gh-plumbing`), reported to the operator | `reusable-release-cd-refresh-master.yml@v3.0.0:659-660` | none |

## Dispatch log

2026-12-26 P1 dispatched to nolte-engineering:fullstack-developer — three rounds, task ci exit 0
2026-12-26 P2 propagation dispatched by the orchestrator (run 51968675142) — refused, classified infra
2026-12-26 security-briefed diff review by general-purpose (read-only) @ f2f087a — no blocking finding
