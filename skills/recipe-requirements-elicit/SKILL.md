---
name: recipe-requirements-elicit
description: "Captures what a Goose recipe must do, as an artifact a stranger can build from. Delegates the interview method and the generic requirement artifact to `nolte-shared:requirements-elicit`; adds only the questions a Goose recipe needs answered — inputs, host capabilities, execution mode, output shape, prohibitions — and checks each answer against the pinned baseline revision. Invoke when the user wants to start a new Goose recipe, says what a recipe should do but has not written it down, or asks for the requirements of a recipe; also German. Don't use to plan the recipe (recipe-plan), to write it (recipe-implement), or for requirements that are not about a Goose recipe (nolte-shared:requirements-elicit directly). Fails closed when nolte-shared is not installed. Supports resume per spec/claude/resumable-work/."
tags: [requirements, goose]
phase: plan
summary: "Elicits a Goose recipe's requirements: the generic interview via nolte-shared, plus the five recipe dimensions and a baseline check."
use_when:
  - "you want to build a Goose recipe and need its requirements written down first"
  - "recipe-plan needs a confirmed recipe requirement artifact that does not exist yet"
dont_use_when:
  - situation: "You already have a confirmed recipe requirement artifact and want the plan"
    alternative: recipe-plan
  - situation: "The requirements are not about a Goose recipe"
    alternative: nolte-shared:requirements-elicit
see_also:
  - nolte-shared:requirements-elicit
  - recipe-plan
resumable: true
---

# Recipe Requirements Elicitation

Phase one of the Goose recipe lifecycle. Produces `project/recipes/<slug>/requirements.md`: what the
recipe must do, stated so that `recipe-plan` — or a person — can build from it without asking the
author. The generic part of the work is done by `nolte-shared:requirements-elicit`; this skill adds
the recipe-specific part and nothing else.

## Why this is a skill, not an agent

- **Mid-flow interactivity is the contract.** The delegated interview is one question per turn with
  teach-back, and the five recipe dimensions are asked the same way. An agent's isolated context
  cannot hold that dialogue.
- **It orchestrates another skill.** `Skill(skill="nolte-shared:requirements-elicit")` runs inside
  this session; the pattern is the one `pull-request-merge` uses for `review`.
- **A persistent on-disk artifact** with a state (`draft` → `confirmed`) that the next phase reads.
- Counter-dimension considered: the baseline check is a read-only computation an agent could do.
  Outweighed because its result is presented to the author for a decision mid-interview, not
  returned as a report afterwards.

## User-language policy

Conduct the interview in the user's language. Write the artifact in English, with the recipe
dimension names and criterion ids verbatim.

## Precondition — the delegation target

Before anything else, check that `nolte-shared:requirements-elicit` is among the skills available in
this session (the available-skills listing names installed plugin skills by their namespaced name).
Do not invoke it to find out: invoking a skill runs it, and the interview must start exactly once,
in step 2 below, after the baseline revision is resolved. If it is not listed — or if the single
invocation in step 2 is refused because the name is unknown — stop and reply exactly:

```text
recipe-requirements-elicit needs nolte-shared:requirements-elicit, which is not installed.
Install the nolte-shared plugin at the first release after v0.1.11 or later from the
nolte/claude-shared marketplace; this plugin's skills/README.md says whether that release exists yet.
Nothing was written.
```

When the delegated skill is installed but stops at its own precondition because its methodology
spec is missing — that is what v0.1.11 does in a repository other than claude-shared — stop and
reply exactly:

```text
recipe-requirements-elicit needs nolte-shared:requirements-elicit, which is installed but stopped
at its own precondition: its methodology spec is not available in this repository.
Use the first nolte-shared release after v0.1.11 or later, which ships that spec to other
repositories; this plugin's skills/README.md says whether that release exists yet.
Nothing was written.
```

In either case, do not conduct an interview of your own in its place, do not try an un-namespaced name, and do not
write any file. The generic method is that skill's, and a copy of it here is the duplicate this
plugin exists to avoid.

## Operations

### 1. `elicit` — the default

1. **Resolve the baseline revision first.** If the operator named one, use it; otherwise take the
   lexicographically greatest directory under `${CLAUDE_PLUGIN_ROOT}/baselines/goose/`. Record the
   concrete id; the word `latest` never appears in an artifact. Read `lifecycle_version` from
   `${CLAUDE_PLUGIN_ROOT}/skills/VERSION.md` and `review_process_version` from
   `${CLAUDE_PLUGIN_ROOT}/process/goose-implementation-review/VERSION.md`.
2. **Run the delegated interview** — the one and only invocation,
   `Skill(skill="nolte-shared:requirements-elicit")`, operation `elicit` — for the recipe as the
   bounded context. It writes `project/requirements/<slug>.md`. Use the same `<slug>`
   for this skill's artifact. Do not ask any generic question through this skill's own text.
3. **Ask the recipe question set** in `references/recipe-question-set.md`: inputs, host
   capabilities, execution mode, output shape, prohibited behaviour. One question or one tightly
   coupled group per turn. Before each question, check `project/requirements/<slug>.md`: what the
   delegated interview already captured — acceptance criteria, constraints, scope boundaries — is
   carried over and confirmed, not asked again. What the author cannot answer becomes an open point.
4. **Run the baseline check** as that file describes: read the pinned revision's `ruleset.md` and
   `coverage.md` at run time and record, per captured requirement, the criterion or gap it meets and
   the consequence. Present each row to the author before writing — this is where a requirement
   that would fail the audit by construction is changed or knowingly kept.
5. **Teach back the recipe profile** — inputs, capabilities, mode, output, prohibitions — in the
   author's terms. On explicit confirmation the state is `confirmed` and the `Teach-back` header
   records the date; otherwise the state is `draft` and the header reads `none`.
6. **Write** `project/recipes/<slug>/requirements.md` from `templates/recipe-requirements.template.md`,
   naming the generic artifact by path, with both version fields and the concrete baseline id.
   Confirm the path back to the user and say which state it is in.

### 2. `validate` — check an existing artifact

Named `validate`, not `audit`, to match the same operation of the delegated
`nolte-shared:requirements-elicit`. Run against a given `project/recipes/<slug>/requirements.md`, hand-written or produced here:

- [ ] The generic artifact named in the header exists
- [ ] `baseline_revision` is a concrete id and exists under `${CLAUDE_PLUGIN_ROOT}/baselines/goose/`
- [ ] Both version fields are present
- [ ] Every input row carries all of: required, default, imports-a-file, serves
- [ ] From `Lifecycle version` 0.3.0 on, every Inputs and Host capabilities row id is a recipe
      requirement `RR-<n>`, with `<n>` a number from 1 written without a leading zero, of any
      length — `RR-1`, `RR-100`; `RR-0` and `RR-01` fail — not a baseline criterion `R-0nn` nor a
      generic requirement `R<n>`, which only appear in other columns. An artifact below 0.3.0, or
      with no readable lifecycle version, fails this item with the note that it needs migrating to
      `RR-<n>`
- [ ] Execution mode is one of `interactive`, `headless`, `both`, with a reason
- [ ] The Baseline check section is present — "none" or rows — and every id in its Criterion or
      gap column exists in the pinned revision
- [ ] Every input that imports a file and is optional appears in the Baseline check with the
      criterion that forbids a default on it
- [ ] Open points are listed, or "none"
- [ ] From `Lifecycle version` 0.2.0 on, the `Teach-back` header is present, as a date or `none`.
      An artifact written under 0.1.0 predates that header and is checked without it; one whose
      lifecycle version cannot be read is checked as 0.2.0 or later
- [ ] `State` is `confirmed` only if no open point remains and, from 0.2.0 on, the `Teach-back`
      header carries a date

Report pass or fail per item. Never fix content: a missing value is the author's to supply.

## Resuming a run

State is persisted to `.resume/recipe-requirements-elicit/<run-id>.yml` after every successful
approval gate — the delegated interview completing, each recipe dimension confirmed (step 3), each
baseline-check row decided (step 4), the teach-back confirmed (step 5) — and after each named phase
boundary, per `spec/claude/resumable-work/` in `nolte/claude-shared`. On re-invocation, scan that directory for `status: in_progress` runs whose
inputs match and offer `resume / start-new / discard`.

## Gotchas

- **Check the listing; do not probe.** Invoking `nolte-shared:requirements-elicit` to see whether
  it exists starts the interview. The available-skills listing answers the question without side
  effects.
- **Installed is not runnable.** At v0.1.11 the delegated skill requires its methodology spec in
  the current repository and stops without it. That stop ends this skill too, with the second reply in the precondition —
not the "not installed" one.
- **A file input imports content.** In Goose, `input_type: file` reads the file and substitutes its
  contents; it is not a path. An author who says "the recipe takes a path" usually means a `string`
  parameter — ask, and record the answer in the "Imports a file" column.
- **`${CLAUDE_PLUGIN_ROOT}` points at the plugin, not at the repository being worked in.** The
  baselines and version files are read from the plugin; the artifacts are written into the working
  repository.

## Hard rules

- Never ask a generic requirements question through this skill's own text; that is the shared
  skill's work.
- Never write a guessed value where the author could not answer; write an open point.
- Never write `latest` as a baseline revision.
- Never mark the artifact `confirmed` without an explicit teach-back confirmation.
- Never omit the Baseline check section; "none" is a claim, silence is not.
- Never proceed without the delegation target; fail closed with whichever of the two replies above matches: not listed, or listed but stopped.
