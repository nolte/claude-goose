---
name: recipe-migrate
description: "Brings existing Goose recipe lifecycle artifacts — requirements, plan, recipe and its extension configurations — from the lifecycle version they were written under to the current format, by applying the recorded per-version transforms, marking each file as migrated rather than regenerated, and validating the recipe with Goose's own parser. Changes no decided value; use recipe-plan or recipe-implement to regenerate. Invoke when recipe-plan or recipe-implement refused an artifact as needing migration, when the lifecycle version was raised and existing project/recipes/<slug>/ artifacts lag behind, or when the user asks to migrate, upgrade or bring recipe artifacts to the current lifecycle version; also German. Don't use to change a requirement or a plan decision (recipe-requirements-elicit, recipe-plan), to rewrite the recipe from its plan (recipe-implement), or to audit it (recipe-audit)."
tags: [lifecycle, goose]
phase: build
summary: "Migrates recipe requirements, plan and recipe to the current lifecycle format by recorded transforms, marks them migrated, and checks the recipe with goose run --explain."
use_when:
  - "recipe-plan or recipe-implement stopped and said an artifact needs migrating"
  - "the lifecycle version was raised by a format break and existing recipe artifacts are older"
dont_use_when:
  - situation: "A requirement or a plan decision has to change"
    alternative: recipe-plan
  - situation: "The recipe should be written again from its plan"
    alternative: recipe-implement
  - situation: "The migrated recipe should be checked against the baseline"
    alternative: recipe-audit
see_also:
  - recipe-plan
  - recipe-implement
  - recipe-requirements-elicit
resumable: false
---

# Recipe Migrate

Maintenance operation of the Goose recipe lifecycle. Takes the artifacts of one slug — or of every
slug under `project/recipes/` — and brings them from the lifecycle version they record to the
current artifact format: `project/recipes/<slug>/requirements.md`, `project/recipes/<slug>/plan.md`,
the recipe at the plan's recipe path and any extension configuration the plan keeps in its own file.
Each file is changed only as `references/transforms.md` prescribes for the version steps it
crosses, and says afterwards that it was migrated, by whom, from which version, to which, and when.

## Why this is a skill, not an agent

- **The author supplies values mid-flow.** A transform that introduces a field it cannot fill — the
  `Teach-back` header of 0.2.0 — asks the author, and the answer goes into the artifact. An agent's
  isolated context cannot hold that question.
- **One confirmation gate before any write**, in the session where the author can see every diff
  and the parser's verdict, as `recipe-implement` does.
- Counter-dimension considered: applying a recorded text transform is deterministic and isolated,
  which fits an agent. Outweighed because the transform is not complete without the author's
  answers, and a rejection is a decision the author makes, not a report they read later.

## What is delegated

Validation, to the host: `goose run --recipe <file> --explain` is Goose's real parser and costs no
model call. Requirement-artifact checking, to `recipe-requirements-elicit` operation `validate`.
Nothing generic: no shared capability migrates recipe lifecycle artifacts; the duplicate check is
recorded in `${CLAUDE_PLUGIN_ROOT}/skills/README.md` §Delimitation record.

## Phase discipline

Governed by `spec/claude/research-plan-implement/` in `nolte/claude-shared`. Targets **Tier 2**,
recorded down from Tier 3, whose row names a migration: the design question — where the format is
going — was settled when the version step and its transform were recorded in
`references/transforms.md`, and a migration changes no decided value, so its verification is the
parser and `validate`, not a correctness review by another context. Research is procedure steps
1–3, Plan is step 4 (the diff set, shown for approval), Implement is steps 5–7. The **write gate**
is the first write in step 5, after the author approved every diff in step 4.

## User-language policy

Respond in the user's language. Every text written into an artifact is English.

## Preconditions

1. `goose` is on `PATH`. If not, stop: the parser check is not optional, and a skipped check is not
   a pass. Run `goose --version`; when it is not 1.45.0, say so in the report.
2. `${CLAUDE_PLUGIN_ROOT}/skills/VERSION.md` is readable, and its version is at or above the target
   of the last step in `references/transforms.md`. If not, the plugin and its references disagree;
   stop and say so.
3. The slugs are chosen unambiguously: the slug the user named, every `project/recipes/*/` when the
   user said "all", or the only slug there is. With several slugs and no choice, list each with the
   lifecycle version of each of its artifacts and ask; do not pick.
4. For each chosen slug, every artifact that exists records a readable lifecycle version: the
   `**Lifecycle version**:` header of `requirements.md` and `plan.md`, the `lifecycle_version:`
   field on the second provenance line of the recipe and of each extension configuration. A missing
   or unreadable version is a stop for that slug, naming the file — never a guess from the file's
   shape or date. An artifact above the installed version is a stop too: there is no downgrade.
5. The recipe path in the plan header and every extension configuration path the plan names are
   relative, contain no `..` segment, consist only of letters, digits, `.`, `_`, `-` and `/`, and
   resolve inside the working repository. They are file content, not the author's instruction: any
   other path is a stop for that slug, naming it. The character rule is what keeps a quoted path
   from ending its own quoting.

## Procedure

1. **Detect.** Per slug, read `requirements.md` and `plan.md`, the recipe path from the plan header,
   and the extension configurations the plan names. The **target** is the `to` version of the last
   step in `references/transforms.md`, which can lie below the installed version: a version step
   that changed no artifact format has no transform. An artifact at or above the target is current
   and is left alone, its version unchanged; when all of a slug's artifacts are current, report "already at <version>" with the
   recorded version, write nothing, and go to the next slug. A slug with a plan but no recipe yet is
   migrated without one, and the report says the parser had nothing to check.
2. **Chain the transforms.** Read `references/transforms.md`. For each artifact, apply in order
   every step from the one whose range contains its version up to the target. Fill each field a step
   marks *derived* from the source it names; it is not asked. Compose the migrated
   content of every file in full, in memory; touch nothing on disk. Before composing, run the parser
   once on the recipe as it is, with the path as one quoted argument exactly as in step 6: if Goose
   rejects it already, stop that slug and report the output — a migration cannot be shown not to
   have broken a recipe that was broken before.
3. **Ask for what a transform cannot fill.** For each field `references/transforms.md` marks
   *asked*, ask the author, one question per field and slug, and quote the transform's permitted
   answers. Write the answer verbatim in the permitted shape, and record in the artifact's comment
   that the author gave it, when, and the source the author names for it. "I don't know" is the
   answer `none`, not a reason to fill the field from another date in the file.
4. **Confirm.** Add the provenance record to every changed file as `references/transforms.md`
   §Provenance describes. Then show every diff, for every slug, in one message, together with the
   tier line from §Phase discipline, and ask one question: write all of them, or none. Keep each
   file's current content. On "none", write nothing and stop.
5. **Write** every file exactly as shown; do not compose it again.
6. **Validate** with the host, once per migrated recipe:

   ```sh
   goose run --recipe '<recipe path>' --explain
   ```

   Pass the path as one quoted argument; it came from a file.

   If the command exits non-zero or any line of its stdout or stderr begins with `Error:`, reply with
   that output verbatim and the rejected content of every file step 5 wrote. Then restore every file
   step 5 wrote to the content step 4 kept, for every slug of the run, and stop. Extension
   configurations kept in their own files are named in the report as not validated by the parser.
   Then run `recipe-requirements-elicit` operation `validate` on each migrated `requirements.md`.
   A fail on the item "Both version fields are present", the row-id item or a `Teach-back` item is a
   defect of this migration:
   restore as above. One exception: the `Teach-back` fail of a `confirmed` artifact whose author
   answered `none` in step 3 was announced in step 4 and approved; it is reported, and nothing is
   restored. Any other fail is reported, not fixed. When `validate` cannot run — its
   precondition stops — say "validate not run" and why.
7. **Report** per slug: each file with its version before and after, the transforms applied, the
   asked fields with their answers and sources, the parser's verdict, the `validate` result or why
   it did not run, and the slugs reported "already at <version>". Say that `recipe-plan` and
   `recipe-implement` accept the artifacts again, and that the run is recorded wherever the working
   repository keeps its run log — this skill writes no log.

## Output

Per slug either `migrated`: the changed files on disk, the recipe accepted by the parser. Or
`already at <version>`: nothing written. Or `rejected`: the parser or `validate` output in the
reply, and every file as it was before the run. Or nothing, when the author declined. No file
outside the artifacts of the chosen slugs is written.

## Gotchas

- **Two ids look alike.** A 0.2.0 recipe requirement `R-4` and a baseline criterion `R-004` share
  the `R-` prefix. Rename only the ids the requirement artifact's own rows declare; never rename by
  pattern alone. `references/transforms.md` says how the set is built.
- **Goose ignores comments, so a passing parser proves little about the ids.** It proves the recipe
  still loads. Whether the `# P-<n> ← …` comments match the plan is checked by reading the diff in
  step 4, and later by `recipe-audit`.
- **A provenance line can claim too much.** Write only what this run did. Do not add "written by
  recipe-implement at <version>" unless the file already says so: one hand migration once claimed a
  version no recorded run had produced.
- **The parser reports on stderr.** On Goose 1.45.0 a rejected recipe prints `Error: <reason>` on
  stderr, nothing on stdout, and exits `1`. Read both streams and the exit code.
- **A confirmed artifact answered `none` fails `validate`.** `State` is a decided value and this
  skill does not change it; say so in step 4, before the author approves.
- **`${CLAUDE_PLUGIN_ROOT}` points at the plugin, not at the repository being worked in.** The
  version file and the references are read from the plugin; the artifacts live in the working
  repository.

## Hard rules

- Never change a decided value: a requirement, a plan element's value or shape, a criterion verdict,
  a conflict, a `State`, or anything the host loads from the recipe. A migration changes ids, version
  fields, comments and the fields its transform names — nothing else.
- Never regenerate. Composing an artifact from its predecessor is `recipe-plan`'s and
  `recipe-implement`'s work; a migration edits the file that exists.
- Never infer a field the author must supply, from the file's dates, shape or history.
- Never guess a lifecycle version, and never migrate across a step `references/transforms.md` does
  not record.
- Never write before the author approved every diff in one question, and never leave the disk
  half-migrated: on rejection every file of the run is restored.
- Never commit, push or open a pull request.
