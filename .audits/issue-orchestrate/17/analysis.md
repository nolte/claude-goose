---
artifact-type: issue-orchestration-analysis
repo: "nolte/claude-goose"
issue: "17"
classification: "feature-request"
secondary-classes: []
route: "direct"
status: approved
created: "2026-12-24"
---

# Issue Orchestration — Pre-analysis

## Issue metadata

- **Repository**: nolte/claude-goose
- **Issue**: #17 — Add a read-only reviewer for Spec Kit design-artifact drift (contracts, data model)
- **URL**: https://github.com/nolte/claude-goose/issues/17
- **Labels**: enhancement, agents
- **Linked items**: #11, #15 (the recurrences cited as evidence; both merged)
- **Prior art checked**: no `.claude/agents/` directory, no agent in `.claude-plugin/` or `skills/` (established: `ls .claude` lists only `skills`); no open PR references #17
- **Working copy**: /home/nolte/repos/.worktrees/claude-goose/issue-17; no `task worktree:add` in this repository; created via fallback `git worktree add -b` by the orchestrating run; ignore check `git check-ignore` on `.audits/x`: not ignored
- **Lane**: yes, dispatched by `backlog-delivery-orchestrate`; ends at committed-locally
- **Requirements gate**: no `project/requirements/` artefact for this issue. Operator override, recorded by the orchestrating run: the operator approved this lane and its scope at the partition gate; the issue body states behaviour, boundary and acceptance itself.

## Classification

- **Primary class**: feature-request
- **Secondary class(es)**: none
- **Rationale**: a new project-local agent, no change to shipped behaviour.
- **Asserted cause verified**: confirmed. `.claude/skills/speckit-analyze/SKILL.md:60` limits the analysis to `spec.md`, `plan.md`, `tasks.md`; `.claude/skills/speckit-converge/SKILL.md:78-79` limits its only write to appending a phase to `tasks.md`. The three evidence commits exist (`git cat-file -t` returns `commit` for c612700, 4744aab, 19716e4) and each changes `specs/005-recipe-lifecycle-skills/` contract or data-model files after a review (`git show --stat`).

## Scope

- **In scope**: `.claude/agents/speckit-artifact-sync-reviewer.md`, read-only (Read, Grep, Glob), with the behaviour the issue specifies.
- **Out of scope**: shipping the agent in `nolte-shared` (outside this repository); fixing drift the reviewer finds on current `develop` (reported back, not fixed here); `skills/VERSION.md` (a project-local agent changes no lifecycle phase's input, output, refusal or delegation, `skills/VERSION.md:11`).

## Route

- **Decision**: direct
- **Rationale**: one outcome, one PR strand, no roadmap item.

## Work packages

### P1 — Author the reviewer agent

- **Problem statement**: no specialist finds statements in `specs/NNN-slug/{contracts/*.md,data-model.md,quickstart.md,research.md}` that a change to skills, templates or artifacts made false or incomplete.
- **Acceptance criteria**: replayed on the parent states of c612700, 4744aab and 19716e4 with those commits' skill changes as input, the written procedure reports the contract and data-model gaps the issue lists; on 49b02ca it reports none; `validate_skills.py` reports no Critical; `tools: Read, Grep, Glob`; `task ci` green.
- **Touched files / artifacts**: `.claude/agents/speckit-artifact-sync-reviewer.md`
- **Specialist**: nolte-claude-dev:claude-plugin-developer
- **Depends on**: none

## Existing installations / upgrade / rollback

P1: not applicable — touches no persisted state, consumer configuration key, invocation name or artifact path. The agent is project-local and not part of the `nolte-goose` plugin (health gate: none, Claude plugin).

## Dependency ordering

P1.

## Risks

- The issue asks for a diff range as input and for a tool list of Read, Grep, Glob. Those tools cannot resolve a diff range. Mitigation: the caller resolves the range to a file list; with no list the agent sweeps every source the feature directories reference.
- `CLAUDE.md` reserves the `speckit-` prefix for vendored skills. The agent keeps the issue's name; the manifest check covers skill files only. Reported to the operator.
- False positives on historical records. Mitigation: the agent excludes done tasks, research ids and `RESULTS.md` by rule, and the 49b02ca replay must be clean.

## Open questions

none

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| A finding targeted `skills/recipe-implement/references/traceability-comments.md` | replay on c612700^ and 4744aab^ | fixed directly | replay output, `Target: skills/...traceability-comments.md:24` | none |
| No split between drift the change caused and drift already there | replay on 49b02ca | fixed directly | ten findings, most on unchanged source lines | none |
| Shortened free-text value in an illustrative example reported | replay on 49b02ca | fixed directly | `contracts/recipe-artifacts.md:137` against `recipe.yaml:19` | none |
| `Glob specs/*/` matches no directory | diff review @ 416f0f8 (B1) | fixed directly | `rg --files -g 'specs/*/'` prints nothing | none |
| Drift caused by a removal mis-sorted or dropped | diff review @ 416f0f8 (B2) | fixed directly | agent file lines 51, 154, 204 at 416f0f8 | none |
| Check C scope, missing checklist, stop format, generic-key mapping, vendored list, template lists | diff review @ 416f0f8 (N1-N5, N7) | fixed directly | review report | none |
| no blocking findings; four non-blocking residuals | diff review @ d5ea98d | reported to the orchestrating run | review report | none |
| Acceptance "none on 49b02ca" refuted: the tree carries real drift | replay on 49b02ca @ d5ea98d | reported to the orchestrating run, not fixed here | `contracts/skill-interfaces.md:55,74` lack the refusal of `skills/recipe-plan/SKILL.md:60`, `skills/recipe-implement/SKILL.md:57` | none |

## Dispatch log

2026-12-24 P1 dispatched to nolte-claude-dev:claude-plugin-developer — agent file authored, validator clean; two follow-up rounds for replay and review findings
