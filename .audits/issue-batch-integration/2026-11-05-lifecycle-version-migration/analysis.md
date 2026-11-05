# Group pre-analysis: 2026-11-05-lifecycle-version-migration

> Run-scoped artifact. Committed on the integration branch, removed with a fix-forward
> `git rm` before the bundle merges. It must never reach the default branch, and it must
> never be hidden behind a `.gitignore` entry.

## Scope of this analysis

**Research question:** Which open issues in nolte/claude-goose (#12, #13, #14, #16, #17 on 2026-11-05) form one logical change, and what does that change have to touch?

**The group's single logical change, in one sentence:** Lifecycle artifacts record which version produced them and which version their chain started from, and a lifecycle format break is carried to existing artifacts by a migration skill instead of by hand.

**Out of scope:**

- #13: the review binding under `process/`, which shares no file with the group.
- #14: a gate check class in `.pre-commit-config.yaml`, which only coincides in time with the group.
- #17: a new reviewer agent, which shares no file with the group.

All three are processed individually with `issue-orchestrate`. Published baseline revisions and `RESULTS.md` history stay untouched.

**Tier:** 2. The group stays in one repository. The artifact contract (`specs/005-…/contracts/recipe-artifacts.md`) is repository-internal and not a published cross-repository contract.

## Members

| Issue | Class | Admitting predicate | Evidence |
|---|---|---|---|
| #16 | feature-request | dependency chain (prerequisite of #12) | #16 names #12 as "the next format change already queued". `recipe-plan`/`recipe-implement` refuse artifacts below 0.3.0 and say "needs migrating", but no skill migrates (`skills/recipe-plan/SKILL.md` precondition 3) |
| #12 | spec-change | dependency chain (format break consumed by #16) | #12 adds an artifact header field. Per `skills/VERSION.md` §Semantics, an artifact without that field is no longer accepted, so a break is MINOR while 0.x and needs a migration |

All authors are `nolte`, the repository owner and therefore trusted (`gh issue list --json author`).

**Dependency ordering:** #16 → #12. #16 ships `recipe-migrate` with the 0.1.0→0.2.0 and 0.2.0→0.3.0 transforms. #12 then adds the 0.3.0→0.4.0 transform and migrates `baseline-drift-check` by that procedure.

**Shared touch surface:**

- `skills/VERSION.md`
- `skills/README.md` (delimitation record)
- `specs/005-recipe-lifecycle-skills/contracts/recipe-artifacts.md`
- `specs/005-recipe-lifecycle-skills/data-model.md`
- `project/recipes/baseline-drift-check/{plan.md,requirements.md}`
- `recipes/baseline-drift-check/recipe.yaml`
- `tests/goose-implementation-review/RESULTS.md`

## Mode decision

**Mode:** A, a single strand.

**Reason:** neither member is likely to need removal. Both are owner-authored, and acceptance is defined in the issues. #12 is entangled with #16 by construction: removing #16 would leave #12's break without its migration. Both members overlap heavily on the touch surface, so separate sub-branches would only produce conflicts.

## Structural finding

**Cluster shape:** symptom cluster.

**Root cause:** The lifecycle versions its artifact format (`skills/VERSION.md`) but treats the version as carried data. Every phase copies the requirement artifact's value unchanged (`skills/recipe-plan/SKILL.md` precondition 3). Nothing performs a version step.

- #12 is the symptom on the recording side: the version a phase produced is lost.
- #16 is the symptom on the transition side: a break is migrated by hand.

**Process finding:** a format break was carried out by hand in #15. The pre-merge review then found two provenance defects: a version no run produced, and a Teach-back date with no recorded source. That needed a second commit (`19716e4`). The preventive change is #16 itself, so no separate issue is filed.

**Preventive change:** `recipe-migrate` applies recorded per-version transforms and marks every migrated file as migrated. #12 makes every artifact state its producing and origin version, so a reader can tell a migrated artifact from a regenerated one.

**Recurrence fed to the portfolio loop:** "lifecycle artifact migrated by hand" has 1 recurrence (#15 WP-3). It is recorded in #16 with a high-impact justification.

## Plan approval

**Authorised by:** `2026-11-05-lifecycle-version-migration/plan-approval`, covering the members, mode, and order above. Any structural regression revokes the approval for undispatched members until it is re-approved.

**Group requirement artifact:** not applicable. This is a symptom cluster. Each member's acceptance is stated in its issue, and the operator decided #12's open format question on 2026-11-05: **both versions**.

- `lifecycle_version`: the version of the skill that wrote the artifact.
- `origin_lifecycle_version`: the version of the requirement artifact the chain started from.

## Completeness matrix

Columns are what this repository ships: skills (plugin), lifecycle specs (`specs/005`), lifecycle artifacts and recipe, run record (`RESULTS.md`), docs (`README.md`, `CLAUDE.md`, `skills/README.md`), and the gate (`task ci`, `validate_skills.py`). It ships no `spec/` tree, no unit tests, and no generated index.

| Member | Skills | Lifecycle specs | Artifacts and recipe | Run record | Docs | Gate |
|---|---|---|---|---|---|---|
| #16 | New `skills/recipe-migrate/SKILL.md` plus `references/transforms.md` (0.1.0→0.2.0, 0.2.0→0.3.0). `skills/VERSION.md` gets a new operation entry; check: `python3 …/scripts/validate_skills.py skills/recipe-migrate` with no Critical | `contracts/skill-interfaces.md`: a section for `recipe-migrate`; check: read against SKILL.md boundary sentence | No-op on `baseline-drift-check` at 0.3.0; check: procedure step 1 reports "already at 0.3.0". A fixture copy at 0.2.0 reproduces `49b02ca`'s content; check: `diff` against `git show 49b02ca:<path>` minus the provenance line | Entry for the fixture run with its `diff` output | `skills/README.md`: delimitation row and duplicate-check result. `README.md:148` "four lifecycle skills" becomes five. `CLAUDE.md` §"The recipe lifecycle plugin" names five skills; check: `grep -n 'four' README.md CLAUDE.md skills/README.md` | `task ci` exit 0 |
| #12 | `recipe-plan` and `recipe-implement` write `lifecycle_version` as their own installed version plus `origin_lifecycle_version` from the input. Updated templates and `traceability-comments.md` provenance block. Refusal below 0.4.0. `recipe-migrate` `references/transforms.md` gets 0.3.0→0.4.0. `skills/VERSION.md` 0.4.0; check: `grep -rn 'origin_lifecycle_version' skills/` lists every template and both skills | `contracts/recipe-artifacts.md` header blocks and `data-model.md` header row and validation; check: `grep -n 'origin_lifecycle_version' specs/005-recipe-lifecycle-skills/` | `baseline-drift-check` plan and recipe migrated 0.3.0→0.4.0 by the `recipe-migrate` procedure (requirements gains no field); check: `goose run --recipe recipes/baseline-drift-check/recipe.yaml --explain` exit 0 and no `Error:` line | Entry for the migration with the parser output | not applicable: no README/CLAUDE.md statement names the provenance fields (check: `grep -n 'lifecycle_version' README.md CLAUDE.md` before the change) | `task ci` exit 0 |

## Risks

- **The installed plugin is a cached snapshot.** `~/.claude/plugins/cache/nolte-goose/nolte-goose/f91f3df26194` is older than this branch, so `recipe-migrate` cannot be invoked as a skill in this session. Its acceptance runs are carried out by following its procedure and are recorded as such. A real invocation stays "not run".
- **Fixture equivalence can be weak.** "0.2.0 fixture reproduces `49b02ca`" holds only if the fixture is derived from `49b02ca`'s parent artifacts at 0.1.0/0.2.0. The fixture is `git show 7c72960:<path>`, the pre-#15 state, with its version set to 0.2.0.
- **Breaking twice in one day.** 0.3.0 shipped today, and 0.4.0 breaks again. Only one artifact exists, which keeps the cost low.

## Open questions for the operator

- none. Membership, mode, order and #12's format were decided on 2026-11-05.

## Member results

| Member | Specialist | Check | Actual output |
|---|---|---|---|
| #16 | nolte-claude-dev:claude-plugin-developer (16-1); generalist (16-2, 16-3) | `python3 …/claude-shared/scripts/validate_skills.py skills/recipe-migrate` | `validate_skills: 1 artifacts; 0C / 1W / 0S / 0I` — Warning `[skill-management.tag-vocabulary] tags outside the starter vocabulary: ['goose']` (shared by all sibling skills) |
| #16 | generalist, following `references/transforms.md` by a script written from it (not a skill invocation — installed plugin is a cached snapshot) | 0.1.0 fixture from `7c72960` chained to 0.3.0, `diff` against `49b02ca` | differences only in the three provenance/migration-note lines (requirements.md 4 lines, plan.md 2 lines, recipe.yaml 1 line); id set `['R-1','R-2','R-3','R-4','R-5']` |
| #16 | same | `goose run --recipe <fixture>/recipes/baseline-drift-check/recipe.yaml --explain` | exit 0 |

| #12 | nolte-claude-dev:claude-plugin-developer (12-1); generalist (12-2, 12-3) | `python3 …/validate_skills.py skills/` | `validate_skills: 5 artifacts; 0C / 5W / 1S / 1I` |
| #12 | same | `grep -rn 'origin_lifecycle_version\|Origin lifecycle version' skills/ specs/005-recipe-lifecycle-skills/` | hits in recipe-plan SKILL.md and template, recipe-implement SKILL.md, traceability-comments.md, transforms.md, VERSION.md, recipe-artifacts.md, data-model.md |
| #12 | generalist, by hand following transforms.md | `goose run --recipe recipes/baseline-drift-check/recipe.yaml --explain` after the 0.3.0→0.4.0 migration | exit 0, 0 `Error:` lines |

## Deviations

| Member | Kind | What changed |
|---|---|---|
| #12 | local adaptation | The origin value was first set to the requirements' version after the run; the bundle review showed that ties the origin to later migrations. Final rule: no migration moves the origin; it is derived from the earliest migration record, else the plan's version at run start. `lifecycle_version` names the format a file conforms to |
| #16 | local adaptation | Migration target is the last transform step's `to`, not the installed version, so a compatible MINOR (0.4.0's skill addition) does not rewrite current artifacts; contract wording aligned. The skill writes no run log (a consumer repository has no `RESULTS.md`); the group records its runs here. `recipe-requirements-elicit` `validate` added as the post-migration check |
| #16 | local adaptation | `49b02ca` plan.md says "content unchanged" although ids were renamed — false; corrected in #12's migration of that file |

## Findings

| Finding | Source | Outcome | Reproduction | Issue |
|---|---|---|---|---|
| transforms.md 0.3→0.4: origin tied to current requirements.md breaks on later migration, and is not the chain's origin | pre-merge review of the bundle | fixed directly — origin is never moved; derived from the earliest migration record or the version at run start | fixture 0.1.0→0.4.0 derives `0.1.0` | — |
| plan.md: #10 migration record rewritten | same | fixed — record kept verbatim, correction added in the new record | `git diff 49b02ca -- project/recipes/baseline-drift-check/plan.md` shows the #10 line unchanged | — |
| traceability-comments.md: extension configs without provenance | same | fixed — the reference says each extension config in its own file starts with the same block (recipe-implement step 2 already required it) | read | — |
| `lifecycle_version` "of the skill that wrote it" vs migration | same | fixed — "or the recipe-migrate that last migrated it" in both skills, the reference and the data model | grep | — |
| stale "carried unchanged" sentence in migrated plan | same | fixed — the 0.3→0.4 step replaces it; applied to baseline-drift-check | diff | — |
| skill-interfaces.md recipe-migrate row vs SKILL.md (validate delegation, restore, refusal, boundary sentence) | same | fixed — aligned; boundary sentence copied from the description | read | — |
| SKILL.md step 6 names a non-existent validate item | same | fixed — names "Both version fields are present" | read | — |
| fixture stopped at 0.3.0 | same | fixed — 0.1.0→0.4.0 chain run and recorded | see Member results | — |
| data-model equality invariant | same | fixed — origin equals the requirement version when the plan was written | read | — |
