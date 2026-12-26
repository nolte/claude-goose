# Contract: Skill Interfaces

**Feature**: `005-recipe-lifecycle-skills` | **Date**: 2026-09-24

The five skills, each with its input, its output, the shared capability it delegates to, and the
boundary sentence its `description` must carry. The boundary sentence is what spec `FR-006` and
`SC-003` are measured on: a reader draws the line between the recipe skill and the shared one from
the two descriptions alone.

Every skill responds in the user's language and writes its artifacts in English (Constitution,
Authoring Constraints). Every skill, on an unknown namespaced delegation target, stops with the
message in §Fail-closed message and does nothing else.

## `recipe-requirements-elicit`

| | |
|---|---|
| Phase | `plan` |
| Input | An informally stated need, in conversation |
| Delegates to | `nolte-shared:requirements-elicit` (`elicit` operation) for the generic interview and `project/requirements/<slug>.md` |
| Adds | The recipe question set (five dimensions: inputs, host capabilities, execution mode, output shape, prohibited behaviour), the baseline check against the pinned revision, and `project/recipes/<slug>/requirements.md` |
| Output | `project/recipes/<slug>/requirements.md` in state `draft` or `confirmed` |
| Resumable | Yes; state under `.resume/recipe-requirements-elicit/<run-id>.yml` per `spec/claude/resumable-work/` |

**Boundary sentence** (verbatim in `description`): "Delegates the interview method and the generic
requirement artifact to `nolte-shared:requirements-elicit`; adds only the questions a Goose recipe
needs answered — inputs, host capabilities, execution mode, output shape, prohibitions — and checks
each answer against the pinned baseline revision."

**Operations**: `elicit` (default); `validate` — checks an existing recipe requirement artifact
against the data-model rules and reports pass or fail per rule, never fixing content.

**Baseline resolution**: `baseline_revision` is resolved at the start of `elicit` to a concrete id
(the operator may name one; otherwise the lexicographically greatest under
`${CLAUDE_PLUGIN_ROOT}/baselines/goose/`) and written into the artifact header. The word `latest`
never appears in an artifact.

## `recipe-plan`

| | |
|---|---|
| Phase | `plan` |
| Input | `project/recipes/<slug>/requirements.md` in state `confirmed` |
| Delegates to | Nothing yet. No released shared capability (claude-shared `v0.1.11`) accepts a bare requirement artifact (research `R3`); upstream accepts one, unreleased, and delegating the plan format follows once it ships (`skills/README.md`, Upstream dependencies) |
| Adds | The requirement-to-element mapping, the criteria table against the pinned revision, the conflicts section, and `project/recipes/<slug>/plan.md` |
| Output | `project/recipes/<slug>/plan.md` in state `ready` or `blocked` |
| Resumable | No; one approval span |

**Boundary sentence**: "Plans a Goose recipe from a confirmed recipe requirement artifact: maps
every requirement to a recipe element, marks every applicable baseline criterion satisfied by
construction or a risk, and returns requirements that cannot be built as named conflicts. Use
`nolte-engineering:implementation-plan-author` for issue-driven plans." Why the skill owns its plan
format is stated in the skill body, not in the `description`.

**Refusals**: input in state `draft` → stop, list the open points. Input whose
`baseline_revision` is not present under `${CLAUDE_PLUGIN_ROOT}/baselines/goose/` → stop, name it.
Input whose `lifecycle_version` is below 0.3.0, missing or unreadable → stop, name `recipe-migrate`.
Coverage incomplete in either direction → stop, name the unmapped ids, write nothing. A conflict is
not a refusal: the plan is written with state `blocked` and the conflicts are listed.

## `recipe-implement`

| | |
|---|---|
| Phase | `build` |
| Input | `project/recipes/<slug>/plan.md` in state `ready` |
| Delegates to | The host's parser for validation: `goose run --recipe <file> --explain`. Nothing authors the recipe on its behalf |
| Adds | The recipe and its extension configuration at the plan's target path, traceability comments, the provenance block, the parser check |
| Output | The recipe file(s) in state `validated`; or a verbatim parser rejection, with the target paths left as they were before the run; or nothing, when the author declined the overwrite |
| Resumable | No; one approval span — every overwrite is confirmed in a single question before the first write |

**Boundary sentence**: "Writes a Goose recipe and its declared extension configuration from a ready
recipe plan, one element per plan entry, each traced back by comment, and validates it with Goose's
own parser before reporting done. Does not open a pull request; use `nolte-shared:pull-request-create`
for that."

**Refusals**: plan in state `blocked` → stop, list the conflicts. Goose not on `PATH` → stop; the
parser check is not optional and a skipped check is not a pass. Plan whose `lifecycle_version` is
below 0.4.0, missing or unreadable → stop, name `recipe-migrate`. Several plans and no slug named →
list each with its state and ask; never pick one.

## `recipe-migrate`

| | |
|---|---|
| Phase | `build` |
| Input | Existing `project/recipes/<slug>/requirements.md`, `plan.md` and the recipe at the plan's target path, at a lifecycle version below the newest artifact format its transforms record — for one slug, several named slugs or all of them |
| Delegates to | The host's parser for validation: `goose run --recipe <file> --explain`; `recipe-requirements-elicit` operation `validate` for each `requirements.md` the run migrates, once as it is before anything is composed and once migrated. Nothing generic; no shared capability migrates these artifacts |
| Adds | The per-version transforms, the fields the author supplies when a transform cannot fill them, a migration note in every migrated file, the rewording of an earlier migration note that names the retired id shape, the parser check |
| Output | Per slug: the artifacts at the newest artifact format version, each marked as migrated; or the artifacts unchanged when they are already current, a precondition, a pre-check or a stop a transform names ends that slug, the author declines the confirmation, or the parser or `validate` rejects the result — a rejection, like a failed write, undoes every slug of the run. Or, for the whole run, nothing written and no report when a file changed since the run read it, also in a run that had nothing to write: the reply names every such file and no slug as migrated or already current. Inside the working repository nothing but those artifacts is written; composed and kept content live in a temporary directory outside it, removed when the run ends unless a write or a restore failed |
| Resumable | No; one approval span — every diff is confirmed in a single question before the first write |

**Boundary sentence**: "Brings existing Goose recipe lifecycle artifacts — requirements, plan, recipe and its extension configurations — from the lifecycle version they were written under to the current format, by applying the recorded per-version transforms, marking each file as migrated rather than regenerated, and validating the recipe with Goose's own parser. Changes no decided value; use recipe-plan or recipe-implement to regenerate."

**Refusals**: Goose not on `PATH` → stop. `skills/VERSION.md` unreadable, or below the target of the
last recorded transform → stop; the plugin and its references disagree. Several slugs and no choice
→ list each with the lifecycle version of its artifacts and ask; never pick. A named slug that is no
directory under `project/recipes/` → stop the run before anything else is read, name it; never skip
it and migrate the rest. A missing or unreadable lifecycle version → stop that slug, name the file.
A `requirements.md` this run migrates without its review process version header → stop that slug,
name the file. An artifact above the installed version → stop that slug; there is no downgrade. A
recipe this run migrates that the parser already rejects before the migration → stop that slug. A
`requirements.md` this run migrates that fails `validate` before the migration — or would fail it
once migrated — on its version fields, its row ids, its `Teach-back` header or its `State`, for a
cause no pending step repairs → stop that slug, name the file and the item; a pending step repairs
only the row ids of a file below 0.3.0 and the missing `Teach-back` header of a file below 0.2.0, so
`confirmed` with an open point, or `confirmed` with a `Teach-back` header already reading `none`,
stops at any version; a fail on another item is reported as pre-existing and does not stop. A recipe
or extension path in the plan that is absolute, has a `..` segment, holds a character other than
letters, digits, `.`, `_`, `-` and `/`, or leaves the repository → stop that slug, before any file
is read at that path. A row id in `requirements.md` that has neither the old nor the new
recipe-requirement shape — the old one, with the single `R`, carries a number from 1 to 99 written
without a leading zero, so after the single `R` a three-digit number, a zero or a leading zero
stops too; the new one, `RR-<n>`, carries a number from 1 written without a leading zero, of any
length, so `RR-0` and `RR-01` stop as well, at the `validate` pre-check when the file is at or
above 0.3.0 and below the target, and where the id set is built when the file is below 0.3.0 or
is current beside a plan or recipe still below 0.3.0 (a current file whose plan and recipe are at
or above 0.3.0 is not read for it), while `RR-100` is valid, stops nothing and has nothing renamed
for it — or no
`requirements.md` to build the id set from → stop that slug. A derived field whose source is
missing or unreadable, such as the origin
lifecycle version of a plan or recipe → stop that slug, name the file. A temporary directory that
lies inside the working repository → stop. A file that changed since the run read it, or is missing
or unreadable when it is compared → stop the run, write nothing and give no report: the reply names
every such file and each slug stopped before, and no slug as migrated or already current. Each file
of a slug not stopped is compared once with the copy taken when it was read, all of them before the
stop is given: before the first write, or before the report in a run that has nothing to write; a
declined run compares nothing. A write or a restore that fails → restore what can be restored, keep
the temporary directory and name its path.
Every stop of one slug happens before any write and leaves the other slugs of the run to proceed;
only a failed write, or a rejection by the parser or `validate` after the write, restores every file
of the run. An author's "I don't know" for an asked
field is the answer `none`, not a refusal. Under `State: confirmed` that answer leaves an artifact
that fails `validate` on its `State` item: the confirmation says so before the author approves, the
fail is reported and restores nothing, and the next run that has to migrate the file stops the slug
at its pre-check — intended, also for a file the skill itself produced — until the author has
settled `State` through `recipe-requirements-elicit` operation `elicit`; the skill never changes
it.

## `recipe-audit`

| | |
|---|---|
| Phase | `review` |
| Input | The five inputs of `process/goose-implementation-review/invocation-contract.md`, with the same names, the same required-or-optional status and the same defaults |
| Delegates to | `${CLAUDE_PLUGIN_ROOT}/process/goose-implementation-review/bindings/claude-code/run.sh` (research `R2`) |
| Adds | Nothing normative. Argument pass-through, the plugin-root resolution, and a summary of where the report is |
| Output | The review report at `output_path`; the skill returns its path and the digest block verbatim |
| Resumable | No |

**Boundary sentence**: "Audits a Goose recipe or extension configuration against a pinned baseline
revision by invoking the review process's Claude Code binding with the process's own five inputs;
states no rule of its own and evaluates no criterion. The rules live in the process's
`constraints.md`; the criteria in the pinned revision's `ruleset.md`."

**Inputs, verbatim from the contract**:

| Name | Required | Default |
|---|---|---|
| `subject_path` | yes | none permitted |
| `baseline_revision` | no | `latest` |
| `output_path` | no | `./review-report.md` |
| `compare_to` | no | `""` |
| `max_bytes_per_pass` | no | `0` |

The skill adds no input. Inside a lifecycle run, the caller passes `baseline_revision` from the
requirement artifact and `output_path` as `project/recipes/<slug>/review-report.md`; those are values,
not changed defaults.

**Refusals**: `${CLAUDE_PLUGIN_ROOT}` unresolved, or the binding's `run.sh` missing or not
executable → stop; the plugin is installed without its process tree. Any non-zero exit of the
binding, its own exit code 2 conditions included (missing subject, missing baselines directory,
`claude` not on `PATH`), is reported with the binding's stderr verbatim. The skill never retries,
never changes an input and never edits the subject.

## Fail-closed message

```text
<skill> needs <plugin>:<capability>, which is not installed.
Install the <plugin> plugin at <minimum release> or later from the
<marketplace> marketplace; this plugin's skills/README.md says whether that release exists yet.
Nothing was written.
```

`recipe-requirements-elicit` has a second form, for a delegation target that is installed but stops
at its own precondition because its methodology spec is missing; it is stated verbatim in that
skill. Both forms write nothing and do nothing else.

The minimum release is the first `nolte-shared` release after `v0.1.11`, the release this feature
was verified against and found insufficient; `skills/README.md` records whether that release exists
yet. It moves only with a recorded re-verification.
