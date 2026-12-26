# Quickstart: Validating the Pipeline

**Feature**: `003-cicd-release-pipeline` | **Date**: 2026-07-31

How to confirm the pipeline works. Each scenario maps to acceptance criteria in [spec.md](./spec.md).
This is a validation guide, not a setup guide.

## Prerequisites

- The remote exists (`git@github.com:nolte/claude-goose.git`) and `develop` is the default branch.
- `task`, `pre-commit`, `vale`, and Goose 1.45.0 installed locally.
- Permission to edit branch protection, for scenarios 5 and 6.

## Scenario 1 — The gate runs on every pull request (US1, FR-009, SC-001)

Open a pull request against `develop` changing one Markdown file.

**Expected**: All eleven check classes report a pass/fail verdict, each separately named in the run
output of two contexts: `shared / Static CI Tests` (nine classes) and `Tooled Checks` (prose and
recipe parse).

**Fails if**: any class is missing, or the run was skipped by a path filter. A path filter is a
decision that some changes need no verification.

## Scenario 2 — Each check can actually fail (FR-010, SC-002) 🎯 the important one

Introduce exactly one defect per class, one at a time:

| Class | Defect to introduce |
|---|---|
| YAML parse and lint | Unbalanced quote in a `*.yml` that is not a recipe, such as `.github/release-drafter.yml` |
| Markdown lint | A violation of the declared style |
| Recipe schema | Set `title: ""` in the review recipe. Removing the field fails recipe parse as well |
| Link check | A relative link to a file that does not exist |
| Prose lint | A word the Vale style rejects |
| Recipe parse | Declare a required parameter that the recipe never uses |
| Format | Trailing whitespace |
| Recipe requirement ids | The id `R-3` in a skill's `SKILL.md` |
| Binding render | A hand-edited line in `bindings/claude-code/run.sh` |
| Portability | An absolute home directory path in `skills/README.md` |
| Manifest integrity | A comment added to `.specify/scripts/bash/common.sh` |

**Expected**: Exactly the corresponding check fails, and the others pass.

**Fails if**: a check passes despite its defect. **That check is not wired**, whatever the green tick
suggests — this is the single scenario that distinguishes a gate from decoration.

## Scenario 3 — Determinism (FR-011, SC-003)

Re-run the gate on the same commit, once with a cold cache.

**Expected**: Identical verdict.

**Note the stated limit**: this holds as long as the `v3.0.0` tag of the shared workflow repository is
not moved. This repository names those workflows by tag, not by commit. See `OMISSIONS.md`.

## Scenario 4 — Same checks locally (SC-004)

On a fresh workstation:

```sh
task ci
```

**Expected**: The same eleven classes, the same verdict as CI.

**Fails if**: a check exists only in a workflow file. A contributor cannot then verify before
pushing, which turns CI into the first place defects surface.

## Scenario 4b — The settings mechanism actually acts on this repository (US2, FR-014)

Before `.github/settings.yml` exists, record the baseline:

```sh
gh api repos/<owner>/<repo> --jq '{default_branch, allow_merge_commit, allow_rebase_merge}'
```

Then commit the file to the default branch and re-run the same command.

**Expected**: `default_branch` becomes `develop`; `allow_merge_commit` and `allow_rebase_merge`
become `false`, inherited from the portfolio commons.

**Fails if**: nothing changes. The App is then not acting on this repository, **whatever its
installation page shows** — and every branch-protection requirement in this feature silently does
nothing. This scenario measures the effect rather than the configuration, which is the only check
that distinguishes the two.

**Note**: the App reacts to pushes touching *this* file. An upstream change to the commons propagates
to nobody until each consumer touches its own copy (`gh-plumbing#331`).

## Scenario 5 — Protection is restored after UI deletion (US2, SC-007)

Delete a branch-protection rule through the platform UI, then let the settings mechanism run.

**Expected**: The rule returns.

**Fails if**: it stays deleted. Protection that only exists in the UI is one click from gone, with no
record that it ever existed.

## Scenario 6 — The release-presentation branch rejects direct pushes (SC-008)

Attempt `git push origin main` with a hand-made commit.

**Expected**: Rejected.

**Fails if**: accepted. `main` is derived from releases; a direct push makes its content
unattributable.

## Scenario 7 — Merge automation (FR-016, SC-006)

Approve a pull request with all required checks green.

**Expected**: It merges into `develop` without a manual click.

## Scenario 8 — Publication refuses without a drafter-produced draft (US3, SC-010)

Run the publish workflow twice, provoking each refusal:

1. A tag with no drafter-produced draft.
2. A hand-crafted tag.

**Expected**: Each refuses with an actionable message.

**Fails if**: any succeeds. Publishing a hand-crafted tag makes provenance unattributable.

Red required checks on `develop` do not cause a refusal: the shared workflow reads no CI status. See
`OMISSIONS.md` § "The publish does not read CI status".

## Scenario 9 — Dry run validates without publishing (FR-022)

Run publish with `dry_run: true` against a valid draft.

**Expected**: Every condition is evaluated; the release stays a draft.

**Fails if**: the release is published. The dry run exists so nobody needs to "just try it" against a
real release.

## Scenario 10 — Publication without hand-editing (SC-009)

Publish a real release.

**Expected**: No operator ran any release-editing command against the release. No tag was created or
rewritten by the publish operation.

## Scenario 11 — Every omission is answerable (FR-030, SC-012)

For each stage the governing pipeline design names, look it up in `OMISSIONS.md`.

**Expected**: Every stage answers "runs" or "omitted, because …, revisit when …".

**Fails if**: a stage appears nowhere. Silence is indistinguishable from having forgotten it.

## Scenario 12 — No floating references in this repository (SC-013)

```sh
grep -rn 'uses:.*@\(develop\|main\|master\)$' .github/
```

**Expected**: No matches.

**Note**: this checks **this repository's** definitions, and only for branch names. The shared
workflows are referenced by tag, and a tag can be moved. `OMISSIONS.md` records that as a stated
limit.

## Scenario 13 — Portability (FR-032, SC-014)

Copy the added artifacts into a second repository and run `task ci`.

**Expected**: Every class whose subject exists there runs without editing its artifacts. A class whose
subject is absent fails rather than skips, and the consumer removes its hook. `OMISSIONS.md`
§ "Portability: measured in a second repository" records, with dates, which classes that affects and
what to remove.

**Fails if**: a class whose subject exists needs an edit other than those `OMISSIONS.md` records. That
is a Principle I violation, not a configuration step.

## Release gate

Scenarios 1–4 and 8–13 must pass before the pipeline is relied upon.

**Scenario 2 is non-negotiable.** Everything else assumes the checks can fail; if they cannot, every
other green result is meaningless.

Scenarios 5–7 depend on platform permissions and may trail. Propagation starts, but is
**expected to fail** at the push to `main` until the portfolio App holds the `workflows` permission —
see `OMISSIONS.md` § "The propagation stops at a missing permission".
