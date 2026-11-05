# Pre-analysis — nolte/claude-goose#12 (group member)

**Issue**: https://github.com/nolte/claude-goose/issues/12, author nolte (trusted)
**Group**: 2026-11-05-lifecycle-version-migration. `authorised_by: 2026-11-05-lifecycle-version-migration/plan-approval` (resolved)
**Classification**: spec-change, recorded from the authorisation
**Decision (operator, 2026-11-05)**: both versions. `lifecycle_version` is the version of the skill that wrote the artifact; `origin_lifecycle_version` is the requirement artifact's version the chain started from.
**Asserted cause, verified**: "phases carry the requirement artifact's `lifecycle_version` unchanged". `skills/recipe-plan/SKILL.md:58-59` ("The plan carries the input's `lifecycle_version` unchanged") and `skills/recipe-implement/SKILL.md:56-57` say so. Established.

## Format at 0.4.0

| Artifact | `lifecycle_version` | `origin_lifecycle_version` |
|---|---|---|
| requirements.md | version of recipe-requirements-elicit that wrote it (unchanged meaning) | none: it is the origin |
| plan.md | installed version of recipe-plan | requirements.md's `lifecycle_version` |
| recipe (provenance line 2) | installed version of recipe-implement | the plan's `origin_lifecycle_version` |

Transform 0.3.0 → 0.4.0 (derived, not asked): requirements.md gets the version only. plan.md inserts `**Origin lifecycle version**:` after `**Lifecycle version**:` with the slug's requirements.md version *after the run*; the recipe inserts the same value as `origin_lifecycle_version:` into provenance line 2. Corrected during implementation: the pre-step version, first planned, would break the data model's invariant `requirements.lifecycle_version == plan.origin == recipe.origin` right after migration.

## Work packages (inside the group matrix row for #12)

| Id | Package | Specialist |
|---|---|---|
| 12-1 | recipe-plan, recipe-implement (preconditions 3, refusal below 0.4.0), plan template, traceability-comments provenance block, recipe-migrate transforms 0.3.0→0.4.0, VERSION.md 0.4.0 | nolte-claude-dev:claude-plugin-developer |
| 12-2 | contracts/recipe-artifacts.md, data-model.md | generalist (no matching specialist) |
| 12-3 | Migrate baseline-drift-check 0.3.0→0.4.0 following recipe-migrate; goose --explain; RESULTS.md | generalist |
