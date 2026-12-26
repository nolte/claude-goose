# Data Model: CI/CD and Release Pipeline

**Feature**: `003-cicd-release-pipeline` | **Date**: 2026-07-31

The entities here are configuration objects and platform state, not records in a store. "Field"
means a declared key a reader or a check can locate.

## Check Class

One named unit of static verification. Eleven exist: the seven the gate started with (`FR-001` …
`FR-006`, plus format), and four added since — recipe requirement ids, binding render, portability,
and manifest integrity (`FR-033`).

| Field | Required | Notes |
|---|---|---|
| `name` | yes | Reported separately so a failure names its cause (`FR-007`) |
| `entry_point` | yes | A hook in `.pre-commit-config.yaml`, run locally as `task ci:<name>`. Never defined inline in a workflow |
| `scope` | yes | Which files it examines |
| `can_fail` | yes | Must be `true`. **A check configured so it cannot fail is not a check** (`FR-010`) |

| Class | Scope | Fails when |
|---|---|---|
| YAML parse and lint | every `*.yml`, `*.yaml`; the parse hook leaves out `process/` and the review fixtures, the lint hook leaves out `.specify/` | A file does not parse, or breaks the declared style |
| Markdown lint | every `*.md` outside `.specify/`, `.claude/` and `baselines/goose/` | A rule in the declared style is violated |
| Recipe schema | every tracked recipe: the review recipe and `recipes/<name>/recipe.yaml`, not the test fixtures | A recipe does not conform, or none is tracked |
| Link check | relative links and same-document anchors in every `*.md` outside `.specify/` | A linked file or a same-document heading does not exist |
| Prose lint | every tracked `*.md` outside `.specify/`, `.claude/` and `.audits/`; no style applies to `CLAUDE.md` | A Vale rule is violated, or `vale` is missing |
| Recipe parse | the same recipes as the recipe schema class, via `goose run --explain` | Goose's own parser rejects one, none is tracked, or `goose` is missing |
| Format | every tracked text file | Trailing whitespace, missing final newline, mixed line endings |
| Recipe requirement ids | `SKILL.md`, `templates/` and `references/` of every skill, `project/recipes/`, `recipes/` | The old `R-<n>` id shape appears without the allow marker |
| Binding render | every host binding of the review process | A binding differs from what its sources and template render to |
| Portability | `process/`, `baselines/`, `skills/` | A tree is missing, or holds the repository name, an absolute path or a `specs/` reference |
| Manifest integrity | the files hashed in `.specify/integrations/*.json` | A file is missing or differs from its hash |

**Validation**: Every class is separately named in the run output. A class that only ever passes is
suspect until a deliberately introduced defect makes it fail (`SC-002`).

## Branch Role

A branch with a declared purpose, protection, and writer.

| Field | Required | Notes |
|---|---|---|
| `name` | yes | |
| `role` | yes | `integration`, `release-presentation`, or `feature` |
| `written_by` | yes | Who or what may push |
| `required_checks` | conditional | Required for `integration` |

| Branch | Role | Written by | Protection |
|---|---|---|---|
| `develop` | integration | Pull requests only | All eleven check classes required, through two contexts: `shared / Static CI Tests` and `Tooled Checks` (`FR-015`) |
| `main` | release-presentation | Release propagation only | **Direct human push rejected** (`SC-008`) |
| `<prefix>/*` | feature | The contributor | None; targets `develop` (`FR-017`) |

**State transition**: `main` is written **only** by propagation after a publication (`FR-024`). Its
content is derived, never authored. This inverts the repository's current state, where `main` is the
only branch and holds the work directly.

**Validation**: Protection deleted through the platform UI is restored from the declared
configuration (`SC-007`). Declaring it as code is what makes deletion a temporary condition rather
than a silent permanent loss.

## Release

| Field | Required | Notes |
|---|---|---|
| `tag` | yes | Created by the drafting mechanism, never by the publish operation (`FR-021`) |
| `state` | yes | `draft` → `published`. One direction only |
| `notes` | yes | Accumulated by the drafter from merged pull requests (`FR-018`) |
| `triggered_by` | yes | Surfaced in the run (`FR-023`) |

**State transitions**: `absent → draft → published`. The publish operation performs exactly the
second transition and **refuses** in these cases (`SC-010`):

| Refusal | Condition |
|---|---|
| No draft | No draft produced by the drafting mechanism exists for the tag (`FR-020`) |
| Hand-crafted tag | The tag was not produced by the drafter (`FR-021`) |

It does not refuse on failing checks: the shared workflow reads no CI status (`OMISSIONS.md`
§ "The publish does not read CI status").

**Validation**: A published release is never rewritten. The publish operation does not create tags,
which is what keeps the tag's provenance attributable to the drafter alone.

## Pinned Input

Every external thing the pipeline consumes (`FR-012`).

| Field | Required | Notes |
|---|---|---|
| `identifier` | yes | Repository, action, or package |
| `version` | yes | A tag or exact version, never a branch or `latest` |
| `scope_of_guarantee` | yes | What the pin does and does not cover |

| Input | Pinned to | Guarantee |
|---|---|---|
| `nolte/gh-plumbing` | `v3.0.0` | **As long as the tag is not moved.** It is a tag, not a commit. `OMISSIONS.md` § "Transitive pinning" lists what the shared workflows reference behind it |
| `nolte/vale-style` | `v0.1.17` | Full — a package version |
| Goose | `1.45.0` | Full — an installed version |
| Check toolchain | exact versions in `requirements-ci.txt` | The tooled job and `task ci:install`. The shared job installs the `pre-commit` version its workflow pins |

**Validation**: No definition in this repository contains a floating reference (`SC-013`). The
`scope_of_guarantee` field exists because not every pin is unconditional, and recording that is more
honest than a table implying otherwise.

## Omission Record

A stage the governing design names that this repository does not run (`FR-030`).

| Field | Required | Notes |
|---|---|---|
| `stage` | yes | The named stage |
| `reason` | yes | Why it does not apply here |
| `revisit_when` | yes | The condition under which the omission stops being correct |

| Stage | Reason | Revisit when |
|---|---|---|
| Package | No build artifact and no dependency manifest for deliverables | The repository ships something installable |
| Documentation delivery | No documentation site | A site is added |
| Full review runs in the gate | Each consumes a subscription and takes minutes (`FR-031`) | A non-interactive provider makes them cheap |
| Pinning the shared workflows by commit | They are named by tag, and a tag can be moved | The `uses:` lines name a commit SHA, or `gh-plumbing` guarantees that release tags are immutable |
| Release propagation completing | It starts, but the push to `main` is refused: the portfolio App lacks the `workflows` permission | The App installation holds that permission |

**Validation**: For every stage the governing design names, this repository can answer "runs" or
"omitted, because" (`SC-012`). **Silence is not an answer** — an unlisted stage is indistinguishable
from one that was forgotten.

## Relationships

```text
Branch Role ──< required_checks ──> Check Class
     │
     └── integration ──> Release (draft) ──> Release (published) ──> propagation ──> release-presentation

Pinned Input ──> consumed by ──> Check Class and workflow
Omission Record ──> explains absence of ──> Check Class or stage
```

A Check Class is never defined outside `.pre-commit-config.yaml`; the task entry point and both CI
jobs invoke that one definition. Required checks guard the merge into the integration branch, not the
step to `published`, which reads no CI status. `main` never receives a write except from propagation.
