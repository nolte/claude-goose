# Lifecycle Version

**0.7.0**

The semantic version of the four-phase recipe lifecycle — requirements, plan, implementation, audit
— as a multi-stage plan, required by Constitution Principle II ("Plans Are Versioned Artifacts").
It is independent of the repository's release tag and of the review process version.

## Three independent axes

| Axis | Where | Increments when |
|---|---|---|
| **Lifecycle version** | this file | A phase's input, output, refusal conditions or delegation changes |
| **Review process version** | `process/goose-implementation-review/VERSION.md` | The review method changes |
| **Baseline revision** | `baselines/goose/<revision>/` | Criteria or sources change |

Every lifecycle artifact records the first two under distinct names, `lifecycle_version` and
`review_process_version`, and pins the third as `baseline_revision`. With only one of them a reader
cannot tell whether a changed outcome came from a changed phase, a changed review method or a
changed yardstick.

## Semantics

- **MAJOR** — a phase's input or output artifact changes shape so that an artifact written under the
  previous version is no longer accepted by the next phase, or a delegation target changes.
- **MINOR** — a phase gains a capability compatibly: a new operation, a new optional section, a new
  refusal that only rejects input the previous version would have mishandled.
- **PATCH** — wording and clarification with no behavioural change.

While the version is 0.x (pre-release), a change that would be MAJOR raises MINOR, so 1.0.0 stays
the first release.

## History

| Version | Date | Change |
|---|---|---|
| 0.1.0 | 2026-09-24 | Initial. Four skills authored; pre-release |
| 0.2.0 | 2026-11-05 | From the first skill review. `recipe-requirements-elicit`: a `Teach-back` header field, a checkpoint after every approval gate, no criterion id fixed in the question set. `recipe-implement`: refuses an ambiguous plan choice, confirms every overwrite in one question before the first write, and puts the target paths back when the parser rejects the result (not yet exercised in a recorded run; `RESULTS.md` Run 7 predates it). `recipe-audit`: names extension configurations as subjects. All four: a Gotchas section. Artifacts written under 0.1.0 are still accepted: `validate` checks the `Teach-back` header only from 0.2.0 on |
| 0.3.0 | 2026-11-05 | Recipe requirements are `RR-<n>`, distinct from baseline criteria `R-0nn` and generic requirements `R<n>`; `recipe-requirements-elicit` `validate` checks the row ids. Artifacts written under 0.2.0 or earlier are no longer accepted by the next phase: `recipe-plan` and `recipe-implement` stop on them and ask for migration. The one existing artifact (baseline-drift-check) was migrated |
| 0.3.1 | 2026-12-24 | `recipe-audit` wording follows the Claude Code binding: an explicit empty value for an optional input now selects that input's default instead of being refused, and a missing option value is a `run.sh:` line with exit `2` under every shell. The skill's own procedure is unchanged |
| 0.4.0 | 2026-12-24 | Authored 2026-11-05 on 0.3.0, landed after 0.3.1. `recipe-migrate` added: carries existing artifacts across a format break by recorded transforms. Plan and recipe record `lifecycle_version` as the version of the skill that wrote them and `origin_lifecycle_version` as the requirement artifact's version the chain started from; the plan gains an `Origin lifecycle version` header, the recipe's second provenance line an `origin_lifecycle_version` field. Plans below 0.4.0 are no longer accepted by `recipe-implement` and are migrated with `recipe-migrate`; `recipe-plan` still accepts requirement artifacts from 0.3.0 |
| 0.5.0 | 2026-12-24 | From the first run of `recipe-migrate` as an installed skill (#32). New refusals, each for input the previous version mishandled: a `requirements.md` that fails `validate` on its version fields, its row ids, its `Teach-back` header or its `State` — or would fail it once migrated — for a cause no pending step repairs is stopped before any write, alone, where it used to be found after the write and to undo every slug of the run (a pending step repairs only the row ids of a file below 0.3.0 and the missing `Teach-back` header of a file below 0.2.0); a named slug that is no directory under `project/recipes/` stops the run instead of being skipped. An earlier migration record that names the retired id shape is reworded: a renaming pair is left naming only `RR-<n>` and a placeholder named alone becomes plain words, so neither fails a gate on old ids any longer; a concrete old id outside a pair is left and reported. Also: several named slugs; no file is read at a path from the plan before the path is checked; composed and kept content live in a temporary directory outside the working repository, a file changed since it was read stops the run before the write; the provenance clauses are fixed wording. No artifact format changed: `transforms.md` gains no version-step section, the migration target stays 0.4.0, and artifacts at 0.4.0 are current |
| 0.6.0 | 2026-12-25 | From the two decisions #33 left open (#35), both the owner's. The stop for a `confirmed` requirement artifact with `Teach-back: none` is kept, also for one `recipe-migrate` itself produced from the answer `none`: the next run that has to migrate the file stops the slug at its pre-check, and the confirmation and the report now announce that, with what lifts it — the author settles `State` through `recipe-requirements-elicit` operation `elicit`. New refusal: the id set takes an old-shape row id with a number from 1 to 99 only, the number the retired shape and the gate on old ids know, so a declared row id with a longer number stops the slug where 0.5.0 renamed it. An earlier migration record is exempt from every step's rename, also where it names an id from the set, and is owned by the rewording rule alone, which now says that a pair may hold concrete ids and that the record keeps its spelling of the new one; found by a fixture run, in which the 0.2.0 → 0.3.0 step had renamed the old id of a pair first and left a record saying an id was renamed to itself, with no clause and no report entry. No artifact format changed: `transforms.md` gains no version-step section, the migration target stays 0.4.0, and artifacts at 0.4.0 are current |
| 0.7.0 | 2026-12-25 | From the readings #35 left open (#37), each settled by a decision of the owner: the five of the plan, three further ones (the bound in `validate`, the report line for the old form of a long row id, the earliest record without a `from` version) and two that confirm a reading (the stop for a current `requirements.md`; the pair rule stays). One is a new refusal, for input the previous version mishandled: `recipe-requirements-elicit` `validate` passes a row id `RR-<n>` only when `<n>` is a number from 1 written without a leading zero, of any length, so `RR-0` and `RR-01` fail the row-id item where 0.6.0 passed them, and `recipe-migrate` stops a slug whose `requirements.md` carries such a row — at its pre-check for a file at or above 0.3.0 and below the target, and where the id set is built for a file below 0.3.0 or for a current file whose plan or recipe is still below 0.3.0; a current file whose plan and recipe are at or above 0.3.0 is not read for it. The rest settles readings the 0.6.0 text allowed. The id set: a row already `RR-<n>` contributes its old form only when that form has a number from 1 to 99; a row with a longer number is valid, no stop, contributes nothing and has nothing renamed for it, and where its old form stands in a file below 0.3.0 the report names the line — a gate on the retired shape does not refuse that token, the file there may refer to an id the requirement artifact spells differently, and the content stays. An earlier migration record is defined widely, by what it says of the file: that the file or its ids, also named by their kind, were migrated to a lifecycle version or renamed for one, or that this was attempted, also in part and also when it was taken back; prose that only mentions a version or a migration, or only announces a rename still to come, is none. The pair rule that rewords such a record is unchanged and the same for every record; when a reworded record describes an attempt or a retraction, step 4 also points it out to the author and says that the rewording kept the surrounding words, so the sentence may now read differently from what happened and the author can put it right after the run. The origin rule reads the earliest record in the plan's own comments only — one in `requirements.md` or the recipe gives the plan's origin nothing, an earliest record without a `from` version gives it nothing whatever a later one names, and the plan's own version then applies — and reads the `from` version of a record of an attempt like any other. A line the report names is the line in the file as the run wrote it. The repository's gate on old ids now also reads each skill's `SKILL.md`; the three lines there that name the old shape carry its opt-out marker. No procedure step added or removed. No artifact format changed: `transforms.md` gains no version-step section, the migration target stays 0.4.0, and artifacts at 0.4.0 are current |

**0.x means pre-release.** Per Constitution Principle V the lifecycle is not released until every
skill has performed real work in this repository and one recipe has passed through all four phases.
The first release is 1.0.0.
