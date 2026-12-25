# Transforms

The per-version transforms `recipe-migrate` applies, one section per version step, oldest first.
A step changes exactly what its section lists, plus the version fields and the provenance record
below, which includes the rewording of an earlier migration record; anything else stays
byte-identical. The artifact shapes are those of the artifact contract of the lifecycle at the
step's target version.

## Rules for every step

- **Steps chain in order.** An artifact at 0.1.0 runs 0.1.0 → 0.2.0, then 0.2.0 → 0.3.0, then
  0.3.0 → 0.4.0. The step
  that applies first is the one whose range contains the artifact's version: `from` ≤ version <
  `to`. No step is skipped, and the steps are never merged into one rename.
- **Each artifact chains from its own version.** A slug whose files record different versions has
  each file migrated from the version it records.
- **The version fields move to each step's target.** In every step, the lifecycle version of every
  artifact the step applies to becomes the step's `to` version:
  - `requirements.md` and `plan.md`: the `**Lifecycle version**:` header value;
  - the recipe and each extension configuration in its own file: the `lifecycle_version:` value on
    the second provenance line. The rest of that line, `review_process_version` included, is
    unchanged unless the step's section inserts a field into it.
- **The target is the last step's `to`.** A version step that changed no artifact format — a
  compatible MINOR or a PATCH in `VERSION.md`'s semantics — gets no section here. Artifacts written
  under it are current and keep the version they record. A version between two sections, such as
  0.3.1, has the format of the section below it and starts at the step whose range contains it.
- **Fields marked *asked*** are filled only with the author's answer, in the shape the step permits.
  Never derive them from another field.
- **Fields marked *derived*** are filled from the source the step names, and only from it. They are
  not asked. When that source is missing or unreadable, stop the slug and name the file.
- **Nothing a step writes names an id in the shape it retires.** A repository can gate that shape
  in its lifecycle artifacts, and a migration record that spelled it out would fail the gate the
  migration exists to satisfy. The provenance wording below names only the new shape. The lines of
  this file that have to spell the old shape end in an HTML comment, `recipe-requirement-ids: allow`,
  which is the opt-out of the gate this file's own repository runs over reference files; the comment
  belongs to this file and is never copied into an artifact.
- **The retired shape**, wherever this file says so, is that of a recipe requirement id before
  0.3.0, spelled as an id or as a placeholder for one: the letter `R` alone, with no letter or
  digit before it, then a hyphen, then either
  - a number from 1 to 99 written without a leading zero, and no digit after it: `R-1`, `R-12`; <!-- recipe-requirement-ids: allow -->
  - or one letter standing for the number — bare with no letter or digit after it, in double
    braces with or without spaces inside them, or in angle brackets:
    `R-n`, `R-{{n}}`, `R-{{ n }}`, `R-<n>`. <!-- recipe-requirement-ids: allow -->

  `RR-1`, `FR-1`, `R-004`, `R-<nnn>`, `R-xxx` and `R1` are not of that shape, and `R-0`, a number
  with a leading zero and a number of three digits are not judged: nothing tells them from a
  baseline criterion. This is the class a gate on old recipe requirement ids refuses. It is defined
  here so that it can be followed in a repository that runs no such gate.

## 0.1.0 → 0.2.0

### `requirements.md`

- Insert a `**Teach-back**:` header line directly after the `**State**:` line. *Asked*: the value
  is one of
  - `<YYYY-MM-DD>, confirmed by the author` — the date on which the author confirmed the recipe
    profile, as the author states it;
  - `none` — the author did not confirm a profile, or does not know when.
- If a `**Teach-back**:` header is already present, keep its value and do not ask: it is a decided
  value.
- Record the answer's source in the provenance paragraph (see §Provenance): that the author gave
  it during this migration — the record's own date is the date of the answer, and no second one is
  written — and what the author names as its basis, for example "the date the author states the
  profile was confirmed; no teach-back step recorded it at the time".

### `plan.md`

No content change; only the lifecycle version.

### Recipe and extension configurations

No content change; only the lifecycle version.

## 0.2.0 → 0.3.0

Recipe requirement ids `R-<n>` become `RR-<n>`. <!-- recipe-requirement-ids: allow -->

### The id set

Built once per slug, from `requirements.md`: every id in the Id column of the Inputs and the Host
capabilities tables. Each must have the old shape or already the new one, `RR-<n>`. The old shape
is `R-<n>` with `<n>` a number from 1 to 99 written without a leading zero: `R-1`, `R-12`. <!-- recipe-requirement-ids: allow -->
That is the number the retired shape has (§Rules for every step). The new shape is `RR-<n>` with
`<n>` a number from 1 written without a leading zero, of any length — `RR-1`, `RR-100` — the bound
`validate` of `recipe-requirements-elicit` sets on a row id. A row id of any other shape is a stop
for the slug, wherever this set is built:

- `R-0`, `R-01`, `R-004`, `R-100`, `R4`: it cannot be told apart from a baseline criterion or a
  generic requirement, and the author has to say what it is. After the single `R` a number of
  three digits is such a shape whatever its first digit.
- `RR-0`, `RR-01`: `validate` refuses it as a row id and no rename makes it valid; the author has
  to give the row an id.

Without a `requirements.md` the set cannot be built; stop the slug.

By its version, a `requirements.md` with a row `RR-0` or `RR-01` is stopped as follows. At or
above 0.3.0 and below the target, the pre-check stops the slug first when `validate` runs: it
fails the row-id item, and no pending step repairs that (`safeguards.md`); when `validate` cannot
run (`safeguards.md`, "When `validate` cannot run"), the stop is this one where the set is built,
and none where no set is built. Below 0.3.0, where such a row can stand beside old-shape rows,
`validate` fails the item for the version alone and the pre-check sorts it as repairable; the stop
is then this one, while the files are composed and before any write — the rename would leave a
file that fails the item once migrated. A current `requirements.md` gets no pre-check; the stop is
this one whenever a plan or recipe of the slug is still below 0.3.0, so that the set has to be
built.

The set holds old-shape ids, and nothing else. A row whose id is already in the new shape — a
`requirements.md` migrated before its plan or recipe — contributes the old form of that id, so that
the files of the slug still below 0.3.0 are renamed: a row `RR-1` puts `R-1` into the set. <!-- recipe-requirement-ids: allow -->
It does so only when that old form has the old shape, a number from 1 to 99. A new-shape row
with a longer number — `RR-100` — is valid and contributes nothing: the row is no stop, the slug
goes on, and nothing is renamed for it in any file, its old form included. Where that old form
stands in a file this step applies to, the report names the line (§Earlier migration records,
the paragraph "The old form of a long row id stays too, and is named").

A token is renamed only when it is a member of that set and stands alone: not preceded by a letter,
digit or `-`, and not followed by a digit.
`R-1` is renamed; `RR-1`, `R-10` (when `R-10` is not in the set) and `R-001` are not. <!-- recipe-requirement-ids: allow -->

An earlier migration record is exempt from this step's rename, a member of the set in it included:
§Earlier migration records says what such a record is — one of an attempt, made in part or taken
back, is one too — and alone decides what changes in it. Find the records of a file by that
definition before anything in the file is renamed.

### `requirements.md`

- The Id column of the Inputs and Host capabilities tables.
- The Requirement column of the Baseline check table.
- Every other occurrence of an id from the set: any other table cell, prose and HTML comments —
  outside an earlier migration record (§The id set). Nothing in this file is loaded by the host.

### `plan.md`

- The Serves column of the Elements table, and its Decided value or shape column where it names an
  id from the set, for example a parenthesised id closing "Supplies file reading".
- The Requirement column of the Coverage table.
- Every other occurrence of an id from the set — any other table cell, prose and HTML comments,
  outside an earlier migration record (§The id set) — for example the sentence that says which ids
  are the input and capability ids of requirements.md. Nothing in this file is loaded by the host.

### Recipe and extension configurations

- Only the element comments `# P-<n> ← …`: each set member after the arrow becomes `RR-<n>`. The
  order of the ids and the generic ids `R<n>` stay as they are.
- A set member anywhere else in the file — inside `instructions`, `prompt` or any value the host
  loads — is not renamed. Leave it and name its line in the report: changing it changes what Goose
  loads, which is a plan decision. Say there too that a gate on the old id shape keeps failing on
  that line until the plan is changed.
- A line of the leading comment block that is an earlier migration record is neither of the two:
  no id in it is renamed here, and it is not reported as a value the host loads. §Earlier
  migration records decides what changes in it.

### Left untouched in every file

- Baseline criteria `R-0nn` and the placeholder `R-xxx`, wherever they appear, including the
  Criteria table of `plan.md` and the Criterion or gap column of the Baseline check.
- Generic requirements `R<n>` without a hyphen.
- Plan element ids `P-<n>` and gap ids `GAP-…`.

## 0.3.0 → 0.4.0

The plan and the recipe record two lifecycle versions: `lifecycle_version`, the artifact format the
file conforms to (the version of the skill that wrote it, or of the `recipe-migrate` run that last
migrated it), and `origin_lifecycle_version`, the requirement artifact's version the plan was
produced from. The new field is *derived*, never asked, and **no later step moves it**: a migration
changes the format a file conforms to, not where its chain started.

**The source.** For `plan.md`, in this order:

1. the `from` version of the earliest migration record in the plan's own comments, by hand or by
   this skill — a plan migrated before was produced at that version. Only a record in `plan.md`
   itself is read: one in `requirements.md` or in the recipe says where that file started and gives
   the plan's origin nothing. A record of an attempt, made in part or taken back, is read like any
   other: its `from` version is the one the plan recorded before anything moved it. Only the
   earliest record is read: when it names no `from` version it gives this rule nothing, whatever a
   later record names — no later record is consulted, and item 2 applies;
2. otherwise — also when the slug's only records are in another file, or the plan's earliest
   record names no `from` version — the plan's own `**Lifecycle version**:` as it stood when this
   run started — not the value an earlier step of the same run moved it to.

Under 0.3.0 and earlier `recipe-plan` carried the requirement artifact's `lifecycle_version`
unchanged, so the version a plan was produced at is the requirement version it was produced from.
That is why the value is derivable and nothing the author knows is needed. The recipe takes the
plan's value; a recipe without a plan takes the same rule applied to its own provenance lines.

There is no equality with the current `requirements.md`: a requirement artifact migrated later
records a newer version than the origin its plan names, and that is expected.

### `requirements.md`

No content change; only the lifecycle version. It is the origin and records no origin field.

### `plan.md`

- Insert `**Origin lifecycle version**: <derived as above>` directly after the
  `**Lifecycle version**:` line. *Derived*, as above.
- When the plan's first HTML comment has a sentence saying that the header values, the lifecycle
  version among them by name or as "every header value", are carried unchanged from the artifact
  the plan was produced from — what `recipe-plan` wrote before 0.4.0, matched by what it says, not
  letter for letter — replace that sentence with: "Slug, baseline revision and review process version are
  carried from that artifact; the lifecycle version names the format this plan conforms to, set by
  the skill that wrote or last migrated it, the origin lifecycle version is that of the requirement
  artifact it was produced from."

### Recipe and extension configurations

- On the second provenance line, insert `origin_lifecycle_version: <the plan's origin value>`
  between the `lifecycle_version:` and the `review_process_version:` fields, separated by two
  spaces as the other fields are. *Derived*, as above. For a plan produced at 0.1.0, the line then
  reads:

  ```yaml
  # lifecycle_version: 0.4.0  origin_lifecycle_version: 0.1.0  review_process_version: <semver>
  ```

## Provenance

Every file this run changes records the migration once, covering all steps it crossed. `<from>` is
the version the file recorded before the run, `<to>` the version it records after, `<date>` the
run's date (`date +%F`).

- **`requirements.md` and `plan.md`**: a new last paragraph in the first HTML comment after the
  header lines, separated from the paragraph before it by one empty line. That is its place
  whatever the comment holds: after every earlier record, and after any other paragraph that
  follows one. When there is no such comment, a new one directly after the header lines: an empty
  line, `<!--` on its own line, the paragraph, `-->` on its own line.

  ```text
  Migrated by recipe-migrate from lifecycle <from> to <to> on <date>: <clauses>. <For each asked
  field, one sentence: the value, that the author gave it during this migration, and the basis the
  author named.>
  ```

- **Recipe and extension configurations**: the existing provenance lines stay, apart from the
  version field the step rules move. One comment line is added directly after the last line of the
  leading comment block, before the first blank line:

  ```yaml
  # Migrated by recipe-migrate from lifecycle <from> to <to> on <date>.
  ```

  The line names only this run. It does not state who wrote the file originally or at which
  version unless an existing line already does.

### The clauses

`<clauses>` is one clause per step the file crossed, in step order, joined by a semicolon and one
space. Each clause is the wording below followed by the step's own range in parentheses, as its
section heading gives it — `(0.2.0 to 0.3.0)` also for a file that recorded 0.2.1 — and also when
the file crossed one step only. The wording is fixed; nothing is added to it.

| Step | `requirements.md` | `plan.md` |
|---|---|---|
| 0.1.0 → 0.2.0 | `Teach-back header added` | `content unchanged` |
| 0.2.0 → 0.3.0 | `recipe requirement ids renamed to RR-<n>` | `recipe requirement ids renamed to RR-<n>` |
| 0.3.0 → 0.4.0 | `content unchanged` | `origin lifecycle version <value> derived from <source>` |

- A step that changed nothing in the file but its version field has the clause
  `content unchanged`, whatever the table says: the 0.1.0 → 0.2.0 step of a `requirements.md` that
  already had its `Teach-back` header, the 0.2.0 → 0.3.0 step of a file in which no id was renamed.
- `<source>` is `the earliest migration record` — the plan's own, never another file's, and only
  when that record names a `from` version — or `the plan's own lifecycle version`, by the item of
  §0.3.0 → 0.4.0 "The source" that applied. When the step
  also replaced the comment's sentence on carried header values, the clause continues
  `, sentence on carried header values replaced`.
- When an earlier record was reworded (below), one more clause closes the list, without a range:
  `earlier record reworded`. It says that a record changed and no more: what the rewording left
  in it depends on the case, and the report names it. In a recipe or extension configuration the
  clause goes before the full stop of the added line, after a semicolon and one space; the line
  is then 98 characters long with three-part versions of one digit each, within the 120 a YAML
  lint commonly allows.

Two records as a run writes them, wrapped as §Wrapping says. A `requirements.md` at 0.3.0 with one
earlier record reworded, and a `plan.md` at 0.1.0 with no earlier record:

```text
Migrated by recipe-migrate from lifecycle 0.3.0 to 0.4.0 on 2026-12-24: content unchanged (0.3.0 to
0.4.0); earlier record reworded.
```

The line added to a recipe in the same case:

```yaml
# Migrated by recipe-migrate from lifecycle 0.3.0 to 0.4.0 on 2026-12-24; earlier record reworded.
```

```text
Migrated by recipe-migrate from lifecycle 0.1.0 to 0.4.0 on 2026-12-24: content unchanged (0.1.0 to
0.2.0); recipe requirement ids renamed to RR-<n> (0.2.0 to 0.3.0); origin lifecycle version 0.1.0
derived from the plan's own lifecycle version, sentence on carried header values replaced (0.3.0 to
0.4.0).
```

**Only the sentence for an asked field is not prescribed.** It quotes the basis in the author's
words, so two runs can differ in it, and a file with an asked field is not reproducible byte for
byte. Every other byte this file has a run write is fixed by the step, by this section or by the
file's own content.

### Wrapping

- The record paragraph is filled from its first word: words separated by one space, a line broken
  before the first word that would end beyond column 100, counted in characters.
- A header line or a provenance line a step inserts or changes is one line and is never wrapped.
- A replaced sentence: the paragraph that holds it is filled again, by the same rule, from the line
  on which the replaced sentence began to the paragraph's end. The fragment before the sentence
  stays where it is, at the start of that line, and the replacement follows it after one space.
  The lines above that line keep their breaks.
- Every other line keeps its breaks, also one a rename made longer than 100 columns.

### Earlier migration records

An earlier migration record is a paragraph of an HTML comment in `requirements.md` or `plan.md`, or
a line of the leading comment block of a recipe or extension configuration, that says the file or
its ids were migrated to a lifecycle version, or that this was attempted — by hand or by this
skill, in whole or in part, and also when the attempt was taken back — and whether or not it names
the version migrated from: a recipe line ending "ids migrated by hand to 0.3.0 on 2026-11-05" is
one. Migrated covers a renaming of ids made for or towards a lifecycle version, whatever verb the
record uses. The ids of this file may be named as such or by their kind or number — "the input
ids", "two capability ids", "the first row's id" — and the file need not be named when the
paragraph or line stands in it and speaks of its content. What makes a record is what the
paragraph or line says of this file. One that only mentions the lifecycle, a version or a
migration in general — what a later version changes, how another file was migrated — without
saying that this file or its ids were migrated or renamed so, or that this was attempted, is not a
record, and the steps rename in it as in any other prose; so prose that only announces a rename
still to come is no record and is renamed as ordinary content. A record without a `from` version
counts here and gives the origin rule of §0.3.0 → 0.4.0 nothing to read, also when a later record
of the same plan names one; so does one in a file other than the plan. The record stays where it
is, and the new record goes where §Provenance puts it, which is after it. One thing in it changes:
a mention of the retired shape (§Rules for every step).
No step renames anything in such a record, a concrete id the id set holds included: this section
alone decides what changes in it. Left alone it fails a gate on that shape in a file this run
reports as migrated. A migration record is a comment, not a decided value.

- **Where it applies.** In every file this run changes, after the file's last step and whichever
  steps it crossed: also a file whose steps change no content, such as a `requirements.md` going
  from 0.3.0 to 0.4.0. A file that is current is not changed, and so not here either.
- **Paired with the new shape.** With X a mention of the retired shape — a placeholder or a
  concrete id, in the id set or not — every pair is replaced by the two words "to `RR-<n>`", and
  the words around the pair stay:

  | The record says | It becomes |
  |---|---|
  | "X to `RR-<n>`", as in "ids renamed X to `RR-<n>`" | "to `RR-<n>`": "ids renamed to `RR-<n>`" |
  | "from X to `RR-<n>`" | "to `RR-<n>`" — the "from" goes with X |
  | "X → `RR-<n>`" or "X -> `RR-<n>`" | "to `RR-<n>`" |

  The backticks stand for this file's markup only, and `RR-<n>` for the new shape as the record
  spells it, a placeholder or a concrete id; the record keeps that spelling.
  "first row changed from R-3 to RR-3" becomes "first row changed to RR-3". <!-- recipe-requirement-ids: allow -->
  Only these three forms are a pair. Any other
  wording between the two shapes — "X, not `RR-<n>`" — is no renaming, and X there is a mention
  named alone.
- **A placeholder named alone** — the retired shape spelled with a letter for the number: replace
  the mention with the words `the old id shape`.
- **A concrete id** of the retired shape that is not part of a pair — a number after the hyphen,
  in the id set or not — is left unchanged: the record may be speaking of one requirement, and
  which one is not this run's to decide. Name its line in the report as below.
- **Nothing else in the record changes**: its dates, versions, issue references and other sentences
  stay, and its lines keep their breaks. In `requirements.md` and `plan.md` a line the rewording
  made longer than 100 columns is broken once, at its last space at or before column 100. In a
  recipe or extension configuration the record is one comment line and stays one line, whatever
  its length: a continuation without its `#` would be content the host loads.
- **Never the opt-out.** The `recipe-requirement-ids: allow` comment is not written into the
  artifact in place of the rewording.
- **Shown and named.** A record is reworded when a rule of this section changed it: a pair or a
  placeholder named alone. The rewording is then part of the diff the author approves, has its
  clause in the new record, and is named in the report with its file and line. A line number in the
  report, here and below, is the line in the file as this run wrote it. The pair rule is the same
  for every record. When a reworded record is one by the second part of the definition above — it
  says the migration or renaming was attempted, made only in part, or taken back, rather than made —
  step 4 also points that record out to the author, beside its diff, and says that the rewording
  kept the surrounding words, so the sentence may now read differently from what happened, and that
  the author can put it right after the run. A record in which nothing changed — it holds only a
  concrete id outside a pair — has no clause; its line is reported as below.

**What a run leaves.** An id of the retired shape that no rule above changes stays: one outside
the id set in other prose, a concrete id in an earlier record, one in a value the host loads, and
any in a file that is current and so not changed at all — an earlier record there included. Name
every such line of the slug's artifacts in the report, and say that a gate on the retired shape
keeps failing there.

**The old form of a long row id stays too, and is named.** For each row of `requirements.md` whose
id is `RR-<n>` with `<n>` of three digits or more — valid, and outside the id set (§The id set) —
the token is the letter `R`, a hyphen and that same number, standing alone by the rule of §The id
set: not preceded by a letter, digit or `-`, and not followed by a digit. For a row `RR-100` it is
`R-100`; `RR-100` and `R-1000` do not hold it. Wherever that token stands in a file of the slug
that was below 0.3.0 when the run started — in a comment, in prose or in a value the host loads —
it is not renamed and the content stays as it is. Name each such line in the report, with the row
id, and say two things: a gate on the retired shape does not refuse that token, a number of three
digits being outside that shape; and the token is the single-`R` form of row id `RR-<n>`, so the
file there may refer to an id the requirement artifact spells differently — the author decides. A
slug none of whose rows has such an id has no such line.
