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

Maintenance operation of the Goose recipe lifecycle. Takes the artifacts of one slug, of several
named slugs or of every slug under `project/recipes/`, and brings them from the lifecycle version
they record to the current artifact format: `project/recipes/<slug>/requirements.md`,
`project/recipes/<slug>/plan.md`, the recipe at the plan's recipe path and any extension
configuration the plan keeps in its own file.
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
3. The slugs are chosen unambiguously: the slug or slugs the user named, every `project/recipes/*/`
   when the user said "all", or the only slug there is. Each named slug is the name of one directory
   directly under `project/recipes/`. A name that is not is a stop for the whole run, before
   anything else is read, naming it — never a silent skip that migrates the rest. With several
   slugs and no choice, list each with the lifecycle versions its artifacts record, read as
   preconditions 4 to 6 permit, and ask; do not pick. That listing is a read for display only: it
   takes no copy and decides nothing, and the run directory does not exist yet.
4. For each chosen slug, `requirements.md` and `plan.md` — whichever exist — each record a readable
   `**Lifecycle version**:` header, and a `requirements.md` below the target, which this run
   migrates, a `**Review process version**:` header as well: `validate` fails a requirement
   artifact without both, and no step adds one.
5. The recipe path in the plan header and every extension configuration path the plan names are
   relative, contain no `..` segment, consist only of letters, digits, `.`, `_`, `-` and `/`, and
   resolve inside the working repository. They are file content, not the author's instruction: any
   other path is a stop for that slug, naming it. The character rule is what keeps a quoted path
   from ending its own quoting. Nothing is read at such a path before it passed this check.
6. The recipe and each extension configuration that exists at a path precondition 5 accepted
   records a readable `lifecycle_version:` field on its second provenance line.

A missing or unreadable version field in 4 or 6 is a stop for that slug, naming the file and the
field — never a guess from the file's shape or date. An artifact above the installed version is a
stop too: there is no downgrade.

**A stop for a slug ends that slug alone.** It happens before any write — at a precondition,
at a pre-check of step 2, or where a transform names a stop: nothing of the slug is shown for
approval or written, the reply names the file and the reason, and the other slugs of the run go on.
The first reason found, in the order of this section and of step 2, ends the checking of that slug;
the reply says that what follows in that order was not checked — the remaining preconditions and
pre-checks, and the stops a transform could still name. Only a failed write in step 5 or a
rejection in step 6 undoes the whole run.

Preconditions 4 to 6 and steps 1 and 2 are worked slug by slug, one slug finished before the next;
steps 3 to 7 take the slugs not stopped together. Read `references/safeguards.md` before
precondition 4: from there on each artifact of a chosen slug is copied into the run directory when
precondition 4 or 6 reads the file.

**A run with nothing to write** is one in which no file has an `after/` copy left in the run
directory when step 2 has ended for the last slug: every slug not stopped has only current
artifacts. Steps 3 to 6 then do nothing — step 3 asks nothing, step 4 shows no diff and asks no
question, step 5 writes nothing, step 6 validates nothing. The run makes the comparison of
`references/safeguards.md` §The run directory, which can stop it, and then gives the report of
step 7.

## Procedure

1. **Detect.** Per slug, read `requirements.md` and `plan.md`, the recipe path from the plan header,
   and the extension configurations the plan names. The **target** is the `to` version of the last
   step in `references/transforms.md`, which can lie below the installed version: a version step
   that changed no artifact format has no transform. An artifact at or above the target is current
   and is left alone, its version unchanged; when all of a slug's artifacts are current, compose
   and write nothing for it and go to the next slug: step 7 reports it "already at <version>" with
   the recorded version, and only when the run reaches that report. A slug with a plan but no
   recipe yet is migrated without one, and the report says the parser had nothing to check.
2. **Pre-check, then chain the transforms.** Before composing anything for a slug, check its
   artifacts as they are; either check can stop the slug. `references/safeguards.md` holds the
   sorting of the `validate` pre-check.
   - When the recipe exists and is below the target, run the parser once on it, with the path as one
     quoted argument exactly as in step 6. A current recipe is not written and step 6 does not parse
     it. If Goose rejects it already, stop that slug and report the output — a migration cannot be
     shown not to have broken a recipe that was broken before.
   - When `requirements.md` exists and is below the target, run `recipe-requirements-elicit`
     operation `validate` on it. Step 6 holds this migration to four of its items: "Both version
     fields are present" — the two headers of precondition 4 — the row-id item, the item on the
     `Teach-back` header, and the `State` item. Sort a fail on one of them by its cause, not by the
     file's version. A pending step repairs two causes and no other: the row ids of a file below
     0.3.0, and the missing `Teach-back` header of a file below 0.2.0. Any other cause stops that
     slug, naming the file and the item — also one `validate` reports only after the migration
     because it judges a file by the version it records: a `confirmed` file below 0.2.0 that
     already carries `Teach-back: none`. A fail on any other item does not stop the slug; carry it
     into the report as pre-existing. When `validate` **cannot run** — it replies with the stop
     of its own precondition instead of a pass or fail per item — go on, unless the file itself
     shows that last cause; step 6 reports "validate not run".

   Then read `references/transforms.md`. For each artifact, apply in order every step from the one
   whose range contains its version up to the target, then its rule for earlier migration records;
   no step renames inside such a record, that rule alone decides what changes in it.
   Fill each field a step marks *derived* from the source it names; it is not asked. Compose the
   migrated content of every file as a file in the **run directory**; `references/safeguards.md`
   §The run directory says when and how it is created. Per file it holds `before/<path>`, the byte
   copy taken when precondition 4 or 6 reads the file, and `after/<path>`, the composed content,
   begun here from that copy and complete only after step 4: step 3 fills the asked fields and
   step 4 adds the provenance record. Touch nothing in the working repository.
3. **Ask for what a transform cannot fill.** For each field `references/transforms.md` marks
   *asked*, ask the author, one question per field and slug, and quote the transform's permitted
   answers. Write the answer verbatim in the permitted shape, and record in the artifact's comment
   that the author gave it during this migration and the basis the author names for it. "I don't
   know" is the answer `none`, not a reason to fill the field from another date in the file.
4. **Confirm** — only in a run that has something to write. Add the provenance record to every
   changed file as `references/transforms.md` §Provenance describes. Then show every diff, for
   every slug not stopped, in one message, with the tier line — "Tier 2, recorded down from
   Tier 3: the transforms were settled when they were recorded; verification is the parser and
   `validate`." — and ask one question: write all of them, or none. Each diff is `before/<path>`
   against `after/<path>`, and it shows a reworded earlier migration record like any other change;
   one that says the migration was attempted, made in part or taken back is also pointed out, as
   `references/transforms.md` §Earlier migration records says. For each slug whose asked
   `Teach-back` is `none` under `State: confirmed`, say in that message, before the question: the
   migrated artifact fails `validate` on its `State` item;
   step 6 reports that and restores nothing; and the next run that has to migrate this
   `requirements.md` — after a later format step — stops this slug at its pre-check until the author
   has settled `State` through `recipe-requirements-elicit` operation `elicit` — this skill never
   changes it. On "none", write nothing and stop.
5. **Write** every file exactly as shown: first make the comparison of
   `references/safeguards.md` §The run directory, which stops the run, writing nothing, when a file
   changed since its `before/<path>` copy was taken; then copy each `after/<path>` left in the run
   directory to its path. Do not compose it again. When a copy fails, restore what was written and
   keep the run directory, as `references/safeguards.md` says.
6. **Validate** with the host, once per migrated recipe:

   ```sh
   goose run --recipe '<recipe path>' --explain
   ```

   Pass the path as one quoted argument; it came from a file.

   If the command exits non-zero or any line of its stdout or stderr begins with `Error:`, reply with
   that output verbatim and the rejected content of every file step 5 wrote. Then restore every file
   step 5 wrote from its `before/<path>` copy, for every slug of the run, and stop. Extension
   configurations kept in their own files are named in the report as not validated by the parser.
   Then run `recipe-requirements-elicit` operation `validate` on each migrated `requirements.md`.
   A fail on one of the four items of step 2 is a defect of this migration — the pre-check stopped
   every slug that would fail one of them for a cause no step repairs: restore as above. One
   exception: the `State` fail of a `confirmed` artifact whose author answered `none` for
   `Teach-back` in step 3 was announced in step 4 and approved; it is reported, and nothing is
   restored. The exception is this run's alone: a later run that has to migrate that file stops the
   slug at its pre-check, as announced. Any other fail is reported, not fixed, and marked
   pre-existing when step 2 saw it.
   When `validate` cannot run, as step 2 defines it, say "validate not run" and quote its reply.
7. **Report** per slug: each file with its version before and after, the transforms applied, the
   asked fields with their answers and sources, each earlier migration record reworded with its
   file and line as written, every line left holding an id of the retired shape or the old form of
   a long row id (`references/transforms.md`, "What a run leaves" and the paragraph after it,
   "The old form of a long row id …"), the parser's verdict, the
   `validate` result or why it did not run, the slugs reported "already at <version>" and the slugs
   stopped, each with its file and reason. For each slug the exception of step 6 applied to, repeat
   what step 4 announced: the next run that has to migrate its `requirements.md` — after a later
   format step — stops it at the pre-check until the author has settled `State` through
   `recipe-requirements-elicit` operation `elicit`. Say that `recipe-plan` and `recipe-implement`
   accept the migrated artifacts again, and that the run is recorded wherever the working
   repository keeps its run log — this skill writes no log. A run the comparison stopped gives no
   report: its reply names every changed file and each slug stopped before, with its file and
   reason, and names no slug as migrated or "already at <version>".

## Output

Per slug either `migrated`: the changed files on disk, the recipe accepted by the parser. Or
`already at <version>`: nothing written. Or `stopped`: a precondition, a pre-check of step 2 or a
stop a transform names ended this slug, named with its file in the reply; nothing of it written. Or
`rejected`: the parser or `validate` output in the reply, and every file of the run as it was
before. Or nothing, when the author declined. Or, for the whole run, every file the comparison
found changed since this run read it, named in the reply: nothing written, no report, and no slug
named `migrated` or `already at <version>` — also when the run had nothing to write. Inside the
working repository no file other than the artifacts of the chosen slugs is written; the run
directory lies outside it and is gone when the run ends, unless a write or a restore failed — then
the reply names its path.

## Gotchas

- **Two ids look alike.** A 0.2.0 recipe requirement `R-4` and a baseline criterion `R-004` share <!-- recipe-requirement-ids: allow -->
  the `R-` prefix. Rename only the ids the requirement artifact's own rows declare; never rename by
  pattern alone. `references/transforms.md` says how the set is built, that a declared row id of
  that prefix with a number of three digits stops the slug instead, that a row already
  `RR-<n>` with such a number is no stop and has nothing renamed for it, and that a row `RR-0` or
  `RR-01`, which `validate` refuses, stops the slug where the pre-check or the id set meets it.
- **Goose ignores comments, so a passing parser proves little about the ids.** It proves the recipe
  still loads. Whether the `# P-<n> ← …` comments match the plan is checked by reading the diff in
  step 4, and later by `recipe-audit`.
- **A provenance line can claim too much.** Write only what this run did. Do not add "written by
  recipe-implement at <version>" unless the file already says so: one hand migration once claimed a
  version no recorded run had produced.
- **The parser reports on stderr.** On Goose 1.45.0 a rejected recipe prints `Error: <reason>` on
  stderr, nothing on stdout, and exits `1`. Read both streams and the exit code.
- **A confirmed artifact answered `none` fails `validate`, and the next run that has to migrate it
  stops at it.** `State` is a decided value and this skill does not change it; the author settles
  it through `recipe-requirements-elicit` operation `elicit`. Say so in step 4, before the author
  approves.
- **An earlier migration record can fail the gate the migration exists to satisfy.** A hand-written
  record that spells the retired id shape — also one of an attempt made in part or taken back — is
  exempt from every step's rename, also where it names an id from the set; it is reworded as
  `references/transforms.md` §Earlier migration records says, in every file the run changes — also
  one whose steps change nothing else. The opt-out marker of a gate is never written instead.
- **`${CLAUDE_PLUGIN_ROOT}` is where the plugin is installed, whichever repository is worked in.**
  The version file and the references are read from under it; the artifacts are read and written
  in the working repository. The two can be one directory — the plugin's own repository — and are
  still addressed each by its own root.

## Hard rules

- Never change a decided value: a requirement, a plan element's value or shape, a criterion verdict,
  a conflict, a `State`, or anything the host loads from the recipe. A migration changes ids, version
  fields, comments and the fields its transform names — nothing else. An earlier migration record
  is a comment, not a decided value; only its mention of the retired id shape is reworded.
- Never regenerate. Composing an artifact from its predecessor is `recipe-plan`'s and
  `recipe-implement`'s work; a migration edits the file that exists.
- Never infer a field the author must supply, from the file's dates, shape or history.
- Never guess a lifecycle version, and never migrate across a step `references/transforms.md` does
  not record.
- Never write before the author approved every diff in one question, and never leave the disk
  half-migrated: on rejection every file of the run is restored.
- Never read a file at a path taken from the plan before precondition 5 accepted that path.
- Never commit, push or open a pull request.
