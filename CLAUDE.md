# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

`claude-goose` integrates Claude Code as a provider into [Goose](https://github.com/block/goose),
and on top of that ships **reusable, revision-safe multi-stage implementation plans**. It is part
library, part agent integration, developed in the open and used by its own author first.

The governing rules live in `.specify/memory/constitution.md` (v1.0.0, ratified 2026-07-31). Its
six principles are the gate every `plan.md` is checked against, so read it before planning work:
reusability by construction, plans as versioned artifacts, auditable revisions, host-contract
fidelity toward Goose's documented provider interface, dogfooding, and evidence-backed claims.
Principles III and VI are marked NON-NEGOTIABLE.

## The review process (shipped, v1.0.0)

The first feature is built and running. Three top-level trees, split by rate of change:

```
baselines/                    MAINTENANCE.md, VERSION.md, SOURCE-FORMAT.md — the upkeep procedure
baselines/goose/<revision>/   criteria, sources, coverage, criterion format, verification log
process/goose-implementation-review/   the method: process.md, recipe.yaml, report-template.md, VERSION.md
tests/goose-implementation-review/     fixtures, golden files, RESULTS.md, PORTABILITY.md
```

Current revisions: `2026-07-31`, `2026-07-31b`, `2026-08-01`, `2026-08-02` (latest). **Published
revisions are immutable** — the only permitted edit is appending to `verification.md`. Corrections
create a successor. Before publishing one, prove the predecessors are untouched:

```sh
git diff --quiet HEAD -- baselines/goose/<earlier revision>/ || echo "IMMUTABILITY VIOLATION"
```

**Check a source for drift** (`baselines/MAINTENANCE.md` has the full procedure):

```sh
gh api "repos/aaif-goose/goose/commits?path=documentation/docs/<path>.md&per_page=1" --jq '.[0].sha'
```

Compare against the record's `source_commit`. **Never use `ETag` or `Last-Modified`** — they track
site deploys, not content, and would flag every statement on every rebuild.

**Run a review:**

```sh
GOOSE_PROVIDER=claude-acp GOOSE_MODEL=default \
  goose run --no-session --recipe process/goose-implementation-review/recipe.yaml \
    --params subject_path=<path> \
    --params baseline_revision=2026-07-31b \
    --params output_path=./review-report.md
```

Optional: `compare_to=<prior report>` for a delta, `max_bytes_per_pass=<n>` to force partial
coverage. Requires Goose 1.45.0 and `claude-agent-acp`.

**Validate without an LLM call**: `goose run --recipe <file> --explain` runs Goose's real parser.
This is how five of the ten baseline criteria are decided, and it costs nothing.

**Before changing anything here, read `tests/goose-implementation-review/RESULTS.md`.** It records
twelve findings from real runs, several of which contradict what the documentation implies. Three
recur often enough to state up front:

- **A constraint belongs in the recipe's `prompt`, not only in `instructions`** (O-12). Two separate
  parameters were silently ignored when specified only in `instructions`, verbatim and correctly
  rendered. Naming them in `prompt` fixed both on the first attempt.
- **`input_type: file` reads the file and substitutes its contents** (O-6). It is not a path handle.
  That is why file parameters may not carry defaults — a default inlines whatever it points at.
- **Reproducibility is checked on the `DIGEST v1` block, never on whole reports** (O-11). Prose
  varies harmlessly between runs; the digest must not.
- **A revision is checked against its own `criterion-format.md`**, never a later one. That file
  travels inside each revision precisely so old revisions stay interpretable; applying a newer schema
  reports false defects.

## Repository state

Feature 002 (`qa-documentation-base`) is implemented except for `T024` and `T026`, which need a reader
who did not write the material. Beyond the three trees above there are the lifecycle plugin
(`skills/`), its recipes (`recipes/`) and the gate's `scripts/`; there is no dependency manifest and
no compiled language. The Spec Kit scaffold
(`.claude/skills/`, `.specify/`) drives the workflow described below.

Consequences for any work here:

- **There is no build step, but there is a lint step.** Nothing is compiled or packaged; the deliverables are Markdown and YAML. Since feature `003` they are gated statically — run `task ci` (see below). Beyond the gate, verification is full review runs reconciled against golden files under `tests/goose-implementation-review/expected/`, which need a model and therefore stay out of CI.
- **Verify a change to the process by re-running the self-review** — the process reviewing its own directory. It must produce no findings. This is a release condition from Constitution Principle V, not a nicety.
- The constitution **is** ratified (v1.0.0), so the *Constitution Check* gate in every `plan.md` is live rather than vacuous. `plan-template.md:43` resolves its gates from that file at runtime; do not hard-code them into the template.
- Two known template inconsistencies are recorded in the constitution's Sync Impact Report: `spec-template.md:3` says "Feature Branch" although state is not branch-derived, and `tasks-template.md:12` calls tests OPTIONAL where Principle III requires a verification step per stage. Both are upstream-owned — fix via `.specify/templates/overrides/` if they bite.

## The recipe lifecycle plugin (feature 005, authored)

The repository is a Claude Code plugin, `nolte-goose` (`.claude-plugin/`, `skills/`), with four
phase skills — `recipe-requirements-elicit`, `recipe-plan`, `recipe-implement`, `recipe-audit` — and
`recipe-migrate`, which carries existing artifacts across a lifecycle format break. Each phase skill
owns one phase and carries only what is Goose-specific; generic work is delegated to `nolte-shared` and the
skill fails closed when that plugin is absent. `recipe-audit` invokes
`process/goose-implementation-review/bindings/claude-code/run.sh` and adds nothing normative — a skill
that performed the review from `process.md` would be an authored third binding. `plugin.json`
deliberately has no `version`; the lifecycle's own semver is `skills/VERSION.md`.
`.github/release-automation.yml` declares that to the release workflow as an empty list, and the two
must stay in step: without the file a publish fails on the missing key, and a version added without an
entry there is never aligned to the release tag. `skills/README.md`
holds the delimitation record and the upstream dependencies. Runs are recorded in
`tests/goose-implementation-review/RESULTS.md` under "Feature 005".

## CI/CD, branches, and releases (shipped, feature 003)

**Run the gate before pushing — it is one command:**

```sh
task ci
```

That is the entire local contract; `task ci:<class>` runs one class. CI does not call `task`. It runs
the same hook definitions through pre-commit: the shared job runs the default-stage hooks, the tooled
job runs `recipe-parse` and `prose` by id. That shared definition is why a green run locally and a
green run in CI mean the same thing (`SC-004`).

**Never define a check inline in a workflow.** The checks live in `.pre-commit-config.yaml`; the
Taskfile and both CI jobs invoke them from there. A check written directly into a workflow
cannot be run before pushing, which is precisely what the gate exists to prevent. Two hooks — `prose`
and `recipe-parse` — need Vale and Goose and are pinned to the `manual` stage, so they run in the
tooled CI job; a hook with no `stages:` key runs in *every* stage and will silently duplicate work.

Eleven check classes: format, YAML parse + lint, Markdown lint, prose, recipe schema, recipe parse
(`goose run --explain`, the host's real parser at no LLM cost), internal links, recipe requirement
ids (refuses the old `R-<n>` shape of a recipe requirement in lifecycle skill bodies, templates,
references and artifacts; a legitimate mention carries `recipe-requirement-ids: allow` on its line),
binding render
(re-renders every host binding from `constraints.md`, the invocation contract and its template and
compares, so a hand-edit to a generated `run.sh` fails; the repair is to run
`tools/render-bindings.sh`, never to edit the binding), portability
(no repository name, absolute path or `specs/` reference in the reusable trees), and manifest
integrity (recomputes SHA256 over the 20 files the `specify` CLI vendored, so a hand-edit to any of
them fails the gate rather than being noticed later). Two contexts are declared as required on
`develop`: `shared / Static CI Tests` and `Tooled Checks`.

**A class that has nothing to check fails; it does not skip.** pre-commit skips a hook whose `files:`
match nothing and exits 0, so a stale pattern would switch a class off unnoticed. The meta hook
`check-hooks-apply` fails and names any such hook. It guards the hooks and is not a check class
itself. It exempts `always_run` hooks, so those must fail from their own script: `recipe-schema` and
`recipe-parse` do so through `scripts/check-every-recipe.sh`, which holds the one recipe pattern and
selects from the tracked tree. When a recipe moves, change the pattern there.

**Everything under `.github/workflows/` is a thin wrapper** around a shared workflow from
`nolte/gh-plumbing`, pinned at **`@v3.0.0`**. Do not copy shared logic here to patch it — the fix
belongs upstream. Note the pinning limit: this repository names those workflows by tag, and a tag can be
moved. `OMISSIONS.md` states that, and what they reference at `v3.0.0`, rather than claiming "fully
pinned".

**Branch prefixes** (from the governing branching model — branch names and Conventional-Commits
types are deliberately the same tokens, so no translation is needed):

| Prefix | Use |
|---|---|
| `feat/` | A new capability |
| `fix/` | A correction to shipped behaviour |
| `docs/` | Documentation only |
| `chore/` | Maintenance carrying no behaviour change |
| `exp/` | Bounded, throwaway exploration — `exp/YYYY-WW-<theme>` or `exp/NNN-<theme>` |

All of them target `develop`. **`main` is written only by release propagation** — a direct push is
rejected by a repository ruleset, not by `.github/settings.yml`. A check for "is `main` protected?"
must query rulesets *and* classic protection, or it reports 404 and concludes "unprotected" while
pushes are actively being refused. The propagation itself cannot write `main` at present: its push
is refused because the portfolio App lacks the `workflows` permission (`OMISSIONS.md`, "The
propagation stops at a missing permission").

**`OMISSIONS.md` is not optional reading.** It records every stage this pipeline does *not* run and
why, plus several measured corrections to claims that turned out to be wrong. Before concluding that
something is missing, check whether it is missing on purpose.

## The SDD workflow

Work here flows through Spec Kit's spec-driven development pipeline, driven by the ten skills in `.claude/skills/speckit-*`. Because `.specify/integration.json` sets `invoke_separator: "-"`, commands are invoked as `/speckit-plan`, **not** `/speckit.plan`.

```
/speckit-constitution   → .specify/memory/constitution.md   (project principles; do this first)
/speckit-specify        → specs/NNN-slug/spec.md            (creates the feature directory)
/speckit-clarify        → resolves [NEEDS CLARIFICATION] markers in spec.md
/speckit-plan           → plan.md (+ research.md, data-model.md, quickstart.md, contracts/)
/speckit-tasks          → tasks.md
/speckit-analyze        → read-only consistency check across spec/plan/tasks
/speckit-implement      → executes tasks.md
```

Supporting commands: `/speckit-checklist` (domain-specific quality checklist), `/speckit-converge` (diff codebase against spec/plan/tasks, append the unbuilt remainder to `tasks.md`), `/speckit-taskstoissues` (tasks → GitHub issues).

`.specify/workflows/speckit/workflow.yml` bundles specify → plan → tasks → implement with `type: gate` approval steps after spec and after plan; rejecting a gate aborts the run.

Feature artifacts live in `specs/<NNN>-<short-name>/` (three-digit sequential prefix, per `init-options.json: feature_numbering: sequential`). Five exist, `001` to `005`; each one's `tasks.md` says what is still open.

## Feature state is not derived from the git branch

This is the single most surprising part of the setup, and it differs from older Spec Kit versions. `.specify/scripts/bash/common.sh` resolves the "current feature" from explicit state only:

1. `SPECIFY_FEATURE_DIRECTORY` (env var, wins over everything)
2. `.specify/feature.json` → `feature_directory` key, written by `create-new-feature.sh` and by `get_feature_paths()`
3. Otherwise: **hard error**, not a fallback

`get_current_branch()` returns `$SPECIFY_FEATURE` or the empty string — it never shells out to git. With no branch context, `CURRENT_BRANCH` falls back to the feature directory's basename. Likewise, the repo root comes from `SPECIFY_INIT_DIR` or an upward search for `.specify/`, never from `git rev-parse`.

Practical upshot: switching git branches does **not** switch the active feature. `.specify/feature.json` does. Note that `get_feature_paths()` *writes* that file as a side effect unless called with `--no-persist` (which `check-prerequisites.sh --paths-only` does).

## Script contract

The skills never touch `specs/` paths directly — they shell out to `.specify/scripts/bash/` and parse the JSON. Keep that indirection when editing skills; run these from the repo root:

| Script | Used by | Notes |
| --- | --- | --- |
| `create-new-feature.sh [--json] <description>` | `/speckit-specify` | Allocates the next number, creates `specs/NNN-slug/spec.md` from the template, persists `feature.json`. Flags: `--short-name`, `--number` (a *preference* — auto-bumped on collision), `--timestamp`, `--dry-run`, `--allow-existing-branch`. |
| `setup-plan.sh --json` | `/speckit-plan` | Seeds `plan.md`; idempotent (skips if present). |
| `setup-tasks.sh --json` | `/speckit-tasks` | Hard-fails if `plan.md` or `spec.md` is missing. Returns the resolved `TASKS_TEMPLATE` path. |
| `check-prerequisites.sh --json [--require-tasks] [--include-tasks] [--paths-only]` | analyze, implement, clarify, checklist, taskstoissues | `--paths-only` is pure resolution with no validation and no write. |

All emit `AVAILABLE_DOCS` — the subset of `research.md`, `data-model.md`, `contracts/`, `quickstart.md` that actually exists. Path variables are `printf '%q'`-quoted for safe `eval`.

## Template override stack

`resolve_template()` / `resolve_template_content()` in `common.sh` search four layers, highest priority first:

1. `.specify/templates/overrides/<name>.md`
2. `.specify/presets/<preset-id>/templates/` (ordered by `priority` in `.specify/presets/.registry`)
3. `.specify/extensions/<ext-id>/templates/`
4. `.specify/templates/<name>.md` (core)

**To customize a template, add an override — never edit the core file** (see below). Presets may declare a composition `strategy` in `preset.yml` (`replace` | `prepend` | `append` | `wrap` with a `{CORE_TEMPLATE}` placeholder); everything else composes as `replace`. Only `presets/` and `extensions/` exist as concepts here — neither directory is present yet.

## Managed files — do not hand-edit

`.specify/integrations/claude.manifest.json` and `speckit.manifest.json` hold SHA256 hashes of every file under `.claude/skills/speckit-*/SKILL.md`, `.specify/scripts/bash/`, and `.specify/templates/`. Those files are vendored by the `specify` CLI; local edits drift from the manifest and are overwritten on upgrade. Customize through `.specify/templates/overrides/` instead, or through project-local skills that do not carry the `speckit-` prefix.

## Conventions carried by the templates

- **spec.md** is written for non-technical stakeholders: no stack, no APIs, no code. Unknowns are marked inline as `[NEEDS CLARIFICATION: ...]` and resolved by `/speckit-clarify` before planning. Mandatory sections: User Scenarios & Testing, Requirements (`FR-NNN`), Success Criteria (technology-agnostic and measurable).
- **tasks.md** is organized by **user story**, not by layer: Setup → Foundational (blocking) → one phase per user story in priority order (`P1` is the MVP) → Polish. Task IDs are `T001…`, `[P]` marks tasks that are parallelizable because they touch different files, `[US1]` tags story membership. Each user-story phase must be independently completable and testable.
- **plan.md** has a Constitution Check gate; violations that cannot be removed go in the Complexity Tracking table with a justification.
