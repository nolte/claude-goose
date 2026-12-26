# Safeguards

What keeps a `recipe-migrate` run from undoing sound slugs because of an unsound one, and from
losing a file: the `validate` pre-check of procedure step 2, and the rules of the run directory.

## The `validate` pre-check

**When.** For each slug whose `requirements.md` exists and is below the target, so that this run
migrates it. A `requirements.md` that is current is not written and step 6 does not validate it;
it gets no pre-check, and its slug goes on with the plan and the recipe — unless the id set, built
for a plan or recipe below 0.3.0, stops it (`transforms.md` §The id set). A slug without a
`requirements.md` gets none either: below 0.3.0 the id set cannot be built and that step stops the
slug, from 0.3.0 on the plan and the recipe are migrated and the report says that `validate` had
nothing to check.

**What.** Run `recipe-requirements-elicit` operation `validate` on the file as it is. Step 6 holds
the migration to four of its items. A fail on one of them is sorted by its cause, never by the
file's version alone: a pending step repairs exactly the two causes in the middle column, and every
other cause stops the slug, before any write, naming the file and the item — after the write it
could not be told from a defect of the migration.

| `validate` item | A pending step repairs | Stops the slug |
|---|---|---|
| "Both version fields are present" | Nothing | Any fail |
| Row ids are `RR-<n>`, `<n>` from 1 without a leading zero | The fail of a file below 0.3.0: its ids are renamed, and a row id no rename makes valid — any shape but the old one, with a number from 1 to 99, and the new one, so also a row already `RR-0` or `RR-01` beside old-shape rows — is that step's own stop | A fail in a file at or above 0.3.0, a row `RR-0` or `RR-01` included |
| The `Teach-back` header is present, as a date or `none` | A missing header in a file below 0.2.0: the step adds it | A missing header in a file at or above 0.2.0; a header whose value is neither, at any version |
| `State` is `confirmed` only with no open point and a `Teach-back` date | Nothing | `confirmed` with an open point, at any version; `confirmed` with a `Teach-back` header that carries no date, at any version |

**Foresee the migrated file.** `validate` judges a file by the version it records, and a file
below 0.2.0 is checked without the `Teach-back` header. After the migration it is checked with it.
So when a file below 0.2.0 already carries a `**Teach-back**:` header — the step keeps its value
and asks nothing — read that header yourself and apply the last two rows to it: a value that is
neither a date nor `none`, or `none` under `State: confirmed`, stops the slug. This is the only
verdict the pre-check forms itself; every other one is `validate`'s.

A `confirmed` file below 0.2.0 without the header is not stopped: the author is asked in step 3,
and the answer `none` is the exception step 4 announces and step 6 reports.

**The exception is that run's alone.** The file it leaves — `confirmed` with `Teach-back: none` —
fails the `State` item, and the next run that has to migrate it stops the slug by the last row of
the table. That is intended, also for a file this skill itself produced from the answer `none`: no
rule lets the known fail pass, and the stop is not a defect to work around. What lifts it is the
author's: settle `State` through `recipe-requirements-elicit` operation `elicit`, whose teach-back
(its step 5) either confirms the recipe profile and records its date, or leaves the artifact
`draft` with `Teach-back: none`. A migration never does that — `State` is a decided value. Step 4
says the fail, the later stop and what lifts it before the author approves.

**Other items.** A fail on any other item does not stop the slug. Carry it into the report as
pre-existing.

**When `validate` cannot run.** That skill stops at its own precondition — its delegation target
`nolte-shared:requirements-elicit` is not available — and replies with that stop instead of a pass
or fail per item. Go on: precondition 4 covered the version headers, and step 6 will report
"validate not run" with that reply. The foreseen verdict above needs no `validate` — it reads the
file — and still stops the slug.

## The run directory

- **Created once per run** with `mktemp -d`, after preconditions 1 to 3 and before precondition 4
  reads the first artifact of a chosen slug. It must lie outside the working repository; if it
  does not, stop the run. The listing of precondition 3 — several slugs and no choice — comes
  before it exists: a read for display only, which takes no copy and decides nothing.
- **`before/<path>`** is a byte copy of an artifact of a chosen slug, taken when precondition 4 or
  6 reads the file: precondition 4 for `requirements.md` and `plan.md`, precondition 6 for the
  recipe and each extension configuration, after precondition 5 accepted the path. Every later
  read by this skill — the versions, the id set, the composing — is of that copy. The parser and
  `validate` read the file in the working repository; the comparison below is what shows that it
  still held those bytes.
- **`after/<path>`** is the composed content, begun in step 2 from the `before/` copy and complete
  after step 4. A current file has none. Nothing in the working repository is touched before
  step 5.
- **A slug that stops** — at a precondition, at a pre-check, or at a stop a transform names while
  its files are composed — has whatever `before/` and `after/` files it has by then removed at
  once. The directory stays: it holds the other slugs. Steps 4 and 5 cover only what is left in it.
- **The comparison** is made once per run, of every file that has a `before/` copy left in the
  run directory with that copy: `cmp <path> before/<path>`. Its moment depends on whether a file
  has an `after/` copy left in the run directory when step 2 has ended for the last slug. When one
  has, the run writes: compare before the first write of step 5, and not again before the report.
  When none has — every slug not stopped has only current artifacts — the run has nothing to
  write: compare before the report of step 7. A run in which every slug stopped has no copy left
  and compares nothing. On "none" in step 4 there is no write, no report and no comparison.
  Every copy left is compared, whichever file it is of, before any stop is given: the comparison
  does not end at the first file that changed. A file counts as changed since its copy was taken
  when its `cmp` exits non-zero — the bytes differ, or `cmp` could not read the file at its path
  or its copy, which does not show that the file still holds them. When at least one file changed,
  stop the run without writing anything and name every changed file. The report of step 7 is then
  not given, in either kind of run: the reply names no slug as migrated or "already at
  <version>", and still names each slug stopped before, with its file and reason. The comparison
  covers files this run does not write, and that is intended: a current file of a migrated slug,
  which has no `after/`, and the files of a slug whose artifacts are all current, whose copies
  stay because being current is not a stop. A current `requirements.md` or `plan.md` can be an
  input of what is written — the id set for a plan or recipe below 0.3.0 is built from
  `requirements.md`, and the recipe and extension configuration paths are read from `plan.md` —
  and the "already at <version>" line names the version this run read in those bytes, whether or
  not the run writes. The stop writes nothing, so it costs one more run.
- **A copy that fails in step 5**: write no further file, restore from `before/` every file
  already written and the file whose copy failed — it may be half-written — and stop the run.
- **A restore** — after such a failure, or after a rejection in step 6 — copies `before/<path>`
  back for every file step 5 wrote or began to write. A restore copy that fails does not stop the
  others.
- **Removed when the run ends**: after the report, on "none", on a stop that ends the run, after a
  rejection whose restore succeeded. Never on a slug stop. **Kept** when a write or a restore
  failed: say so, and name the directory's path and each file not restored, so that nothing is
  lost.
