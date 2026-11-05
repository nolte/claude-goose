# Transforms

The per-version transforms `recipe-migrate` applies, one section per version step, oldest first.
A step changes exactly what its section lists, plus the version fields and the provenance record
below; anything else stays byte-identical. The
artifact shapes are those of the artifact contract of the lifecycle at the step's target version.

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
  under it are current and keep the version they record.
- **Fields marked *asked*** are filled only with the author's answer, in the shape the step permits.
  Never derive them from another field.
- **Fields marked *derived*** are filled from the source the step names, and only from it. They are
  not asked. When that source is missing or unreadable, stop the slug and name the file.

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
  it during this migration, on which date, and what the author names as its basis, for example "the
  date the author states the profile was confirmed; no teach-back step recorded it at the time".

### `plan.md`

No content change; only the lifecycle version.

### Recipe and extension configurations

No content change; only the lifecycle version.

## 0.2.0 → 0.3.0

Recipe requirement ids `R-<n>` become `RR-<n>`.

### The id set

Built once per slug, from `requirements.md`: every id in the Id column of the Inputs and the Host
capabilities tables. Each must have the shape `R-<n>` with `<n>` a number without a leading zero
(`R-1`, `R-12`), or already `RR-<n>`. A row id of any other shape — `R-004`, `R4` — is a stop for the
slug: it cannot be told apart from a baseline criterion or a generic requirement, and the author has
to say what it is. Without a `requirements.md` the set cannot be built; stop the slug.

A token is renamed only when it is a member of that set and stands alone: not preceded by a letter,
digit or `-`, and not followed by a digit. `R-1` is renamed; `RR-1`, `R-10` (when `R-10` is not in
the set) and `R-001` are not.

### `requirements.md`

- The Id column of the Inputs and Host capabilities tables.
- The Requirement column of the Baseline check table.
- Prose and HTML comments naming an id from the set.

### `plan.md`

- The Serves column of the Elements table, and its Decided value or shape column where it names an
  id from the set, for example "Supplies file reading (R-4)".
- The Requirement column of the Coverage table.
- Prose and HTML comments naming an id from the set, for example "`R-1` … `R-5` are the input and
  capability ids of requirements.md".

### Recipe and extension configurations

- Only the element comments `# P-<n> ← …`: each set member after the arrow becomes `RR-<n>`. The
  order of the ids and the generic ids `R<n>` stay as they are.
- A set member anywhere else in the file — inside `instructions`, `prompt` or any value the host
  loads — is not renamed. Leave it and name its line in the report: changing it changes what Goose
  loads, which is a plan decision.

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

1. the `from` version of the earliest migration record in the plan's comments, by hand or by this
   skill — a plan migrated before was produced at that version;
2. otherwise the plan's own `**Lifecycle version**:` as it stood when this run started — not the
   value an earlier step of the same run moved it to.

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
- When the plan's first HTML comment says that every header value except the recipe path and the
  date is carried from the requirement artifact unchanged — the wording `recipe-plan` wrote before
  0.4.0 — replace that sentence with: "Slug, baseline revision and review process version are
  carried from that artifact; the lifecycle version is that of the skill that wrote or last migrated
  this plan, the origin lifecycle version that of the requirement artifact it was produced from."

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
  header lines, or a new HTML comment directly after them when there is none:

  ```text
  Migrated by recipe-migrate from lifecycle <from> to <to> on <date>: <one clause per step, for
  example "recipe requirement ids renamed R-<n> to RR-<n>">. <For each asked field: the value, that
  the author gave it during this migration, and the basis the author named.>
  ```

  A file whose step changed only the version says so: "content unchanged".
- **Recipe and extension configurations**: the existing provenance lines stay, apart from the
  version field the step rules move. One comment line is added directly after the last line of the
  leading comment block, before the first blank line:

  ```yaml
  # Migrated by recipe-migrate from lifecycle <from> to <to> on <date>.
  ```

  The line names only this run. It does not state who wrote the file originally or at which
  version unless an existing line already does.
- An earlier migration record — by hand or by this skill — is kept as it is. The new record goes
  after it.
