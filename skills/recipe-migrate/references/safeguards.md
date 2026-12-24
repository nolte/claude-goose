# Safeguards

What keeps a `recipe-migrate` run from undoing sound slugs because of an unsound one, and from
losing a file: the `validate` pre-check of procedure step 2, and the rules of the run directory.

## The `validate` pre-check

**When.** For each slug whose `requirements.md` exists and is below the target, so that this run
migrates it. A `requirements.md` that is current is not written and step 6 does not validate it;
it gets no pre-check, and its slug goes on with the plan and the recipe. A slug without a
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
| Row ids are `RR-<n>` | The fail of a file below 0.3.0: its ids are renamed, and a row id that cannot be renamed is that step's own stop | A fail in a file at or above 0.3.0 |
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

**Other items.** A fail on any other item does not stop the slug. Carry it into the report as
pre-existing.

**When `validate` cannot run.** That skill stops at its own precondition — its delegation target
`nolte-shared:requirements-elicit` is not available — and replies with that stop instead of a pass
or fail per item. Go on: precondition 4 covered the version headers, and step 6 will report
"validate not run" with that reply.

## The run directory

- **Created once per run** with `mktemp -d`, before anything is composed. It must lie outside the
  working repository; if it does not, stop the run.
- **Per file** it holds `before/<path>`, a byte copy of the current content, and `after/<path>`,
  the composed content. Nothing in the working repository is touched before step 5.
- **A slug that stops** — at a precondition, at a pre-check, or at a stop a transform names while
  its files are composed — has its `before/` and `after/` files removed at once. The directory
  stays: it holds the other slugs. Steps 4 and 5 cover only what is left in it.
- **Before the first write** of step 5, compare each file with its copy:
  `cmp <path> before/<path>`. A difference means the file changed since it was read: stop the run
  without writing anything and name the file.
- **A copy that fails in step 5**: write no further file, restore every file already written from
  `before/`, and stop the run.
- **A restore** — after such a failure, or after a rejection in step 6 — copies `before/<path>`
  back for every file step 5 wrote. A restore copy that fails does not stop the others.
- **Removed when the run ends**: after the report, on "none", on a stop that ends the run, after a
  rejection whose restore succeeded. Never on a slug stop. **Kept** when a write or a restore
  failed: say so, and name the directory's path and each file not restored, so that nothing is
  lost.
