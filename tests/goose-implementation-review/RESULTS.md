# Test Results

Recorded outcomes of fixture and quickstart runs. **A scenario absent from this file has not been
run.** Nothing here is inferred from reading code; every entry records something that was executed.

**Status as of 2026-07-31: 24 full reviews executed. Process released as 1.0.0. Quickstart 1-9, 11, 12, 13 pass; 10 not runnable with claude-acp.**

## Environment

Goose **1.45.0**, `claude-agent-acp` **0.64.0** on the PATH. Provider is supplied per invocation
(`GOOSE_PROVIDER=claude-acp`, `GOOSE_MODEL=default`); `~/.config/goose/config.yaml` carries no
provider entry.

Two levels of checking are recorded below and must not be confused:

- **Parse-level** — `goose run --explain`. Exercises Goose's real parser, costs no LLM call.
- **Full review** — the process running end to end against a subject. Consumes the subscription.

A golden file that has never been reconciled against an actual run is an expectation, not a verified
result, and is not presented as one. The reconciliation that has happened is recorded in the
verification log; what has not run is listed at the end of this file.

## Reference fixture for SC-005

`fixtures/reference-recipe/recipe.yaml` **is** the definition of "representative size" for `SC-005`
("a triaged findings list within 15 minutes"). The criterion is measured against that file and no
other, so the measurement is repeatable. It carries six parameters across four input types, two
extensions, a sub-recipe reference and a structured response — enough surface for every criterion in
the 2026-07-31 revision to be exercised at least once — and is deliberately conformant, so a timing
run measures the process rather than the effort of writing up defects.

## Open items found during implementation

### O-1 — Extension declaration for file access — RESOLVED 2026-07-31

**Outcome: no declaration is needed, and none was added.** The Developer extension supplies the file
tools this process requires and "is already enabled by default when goose is installed" (S-005).
Declaring it would add nothing.

A second reason to leave `extensions` absent: whether an explicit list *replaces* the defaults rather
than adding to them was not verified. If it replaces them, an incomplete list would silently strip
the very tools the process depends on. Under that uncertainty, not declaring is the safe option.

**Security consequence, now documented in `recipe.yaml` and `process.md` Stage 4.** The same
extension exposes `shell`, `write` and `edit`; goose "can run system commands with your user
privileges and edit any accessible file" (S-005). **The read-only promise of `FR-006` is therefore
enforced by detection, not prevention.** Nothing stops a write to the subject; the checksum
comparison in Stage 4 catches it afterwards. That makes Stage 4 the only real safeguard, which is
why a mismatch discards the report rather than annotating it.

**Open follow-up**: Goose documents per-tool permissions ("Always Allow" / "Ask Before" / "Never
Allow") and `.gooseignore`. Whether either can be set from a recipe — which would turn detection
into prevention for `write`, `edit` and `shell` — has **not** been verified. Worth investigating
before this process is pointed at anything valuable.

### O-2 — Extension entry structure — RESOLVED 2026-07-31

**The concern was justified: the assumed structure was wrong, and it broke two fixtures.**

Declaring extensions as `- type: <type>` with only a `name` is insufficient. Verified against the
parser and the documentation:

| Type | Required fields |
|---|---|
| `inline_python` | `type`, `name`, `code`, `timeout`, `description` (optional `dependencies`) |
| `stdio` | `type`, `name`, `cmd`, `args`, `timeout` |
| `builtin` | `type`, `name` are accepted; the reference gives no dedicated example |

Both affected fixtures were corrected and now parse. This is exactly why the assumption was recorded
as an open item rather than treated as known.

### O-4 — Most, but not all, baseline criteria are enforced by the host parser — RESOLVED 2026-07-31

**Correction to the first version of this entry.** It was headed "Every baseline criterion is
already enforced by the host parser" and claimed R-001 through R-006 were all host-enforced. That
was written having probed only four of them; R-002 and R-003 were assumed, not measured. Measuring
them disproved the claim.

Full results, probing each rule violation in isolation against `goose run --recipe … --explain`
(Goose 1.45.0):

| Criterion | Violation probed | Parser verdict |
|---|---|---|
| R-001 | `description` absent | **rejected** — "missing field `description`" |
| **R-002** | **neither `instructions` nor `prompt`** | **ACCEPTED** |
| R-003 | optional parameter without a default | **rejected** — "Optional parameters missing default values…" |
| R-004 | file parameter with a default | **rejected** — "File parameters cannot have default values to avoid importing s…" |
| R-005 | parameter defined but unused | **rejected** |
| R-005 | template variable undefined | **rejected** — "Missing definitions for parameters in the recipe file: …" |
| R-006 | undocumented extension type | **rejected** — "unknown variant `nonsense_type`, expected o…" |
| R-007 | well-formed `inline_python` | accepted — correctly, it is no violation |

**R-002 is the exception that justifies the whole feature.** The documentation states the rule
plainly — "At least one of `instructions` or `prompt` must be present." — and the parser accepts a
recipe that breaks it. A violating recipe reaches a running system, and nothing but a review reports
why it does nothing useful. Documented rule and implemented behavior disagree.

**Consequence for the feature.** A recipe violating R-001, R-003, R-004, R-005 or R-006 does not
load. For those, the review is not preventing a production defect — it finds the problem earlier and
explains it, where the host emits one terse error and stops.

What the review still adds for these criteria is real but narrower than assumed:

- It inspects material **statically**, without attempting to load or run it — usable against
  repositories one does not want to execute.
- It covers **every** recipe in a subject in one report, rather than one invocation per file.
- It states **why** a rule exists, with its source. The parser emits `Error: …` and stops at the
  first problem; the review reports all findings with rationale.
- It covers `R-007`, which the parser says nothing about: `inline_python` and `stdio` execute code,
  and that is a trust decision, not a schema error.

**Two consequences worth acting on:**

1. **`goose run --recipe … --explain` is a deterministic checker for R-001 through R-006.** Adopting
   it as the `decision_procedure` for host-enforced criteria would make those findings reproducible
   by construction rather than by fixture — directly addressing the deferral recorded in the plan's
   Complexity Tracking.
2. **Future baseline growth should favour criteria the parser does not enforce** — semantics,
   security posture, and practice — since host-enforced ones duplicate a check that already exists.

This finding does not invalidate the feature, but it does narrow what the current baseline is worth.
It is recorded here rather than quietly absorbed, and is the operator's call to act on.

### O-3 — An optional file parameter is unconstructible

Discovered by holding the review recipe to the criteria it enforces on others. Two documented rules
conflict for a single case:

- R-003 — "Optional parameters must have default values"
- R-004 — "File parameters cannot have default values to prevent importing sensitive files"

A parameter that is both optional and of `input_type: file` must therefore both carry and not carry
a default. It cannot be expressed.

**How it was handled here**: `compare_to` names a file but is typed `string`, satisfying both rules.
This is documented inline in `recipe.yaml` rather than silently worked around.

**Why it is recorded**: this is an observation about Goose's rule set, not about any subject, and it
is exactly the kind of finding the dogfooding principle is supposed to produce. Whether upstream
considers it a defect is unknown and is not asserted here.

### O-6 — `input_type: file` imports content; it is not a path

Found on the first real run, which failed with:

```
Failed to read parameter file tests/…/recipe-with-deviations: Is a directory (os error 21)
```

`file` does not mean "a path to a file". Goose **reads the file and substitutes its contents**.
A directory therefore fails outright, and a single file would be inlined — hiding every other file
in the subject from the review.

`subject_path` was changed to `input_type: string`. No default is needed because it is required;
the R-003 default obligation applies only to optional parameters.

**This deepens R-004 beyond what the documentation states.** "File parameters cannot have default
values to prevent importing sensitive files" is not schema tidiness — file parameters *import
content*, so a default path silently inlines whatever it points at. The rule is about data flow.

### O-7 — A headless run needs `prompt`, not just `instructions`

The second attempt failed with `Error: no text provided for prompt in headless mode`. The recipe
declared `instructions` but no `prompt`.

`instructions` describes *how* to work; `prompt` is the starting impulse. Without it a
non-interactive run has nothing to begin, even though the parser accepts the recipe.

**This closes the measurement caveat recorded against R-002.** That criterion noted the parser
accepts a recipe with neither key, but that "whether a full execution also tolerates the omission was
not tested". It does not: such a recipe loads and then fails at run time. R-002's `host_enforced: no`
is therefore correct *and* consequential — the defect survives validation and surfaces only when
someone tries to run the thing.

The review recipe hit this failure itself, which is exactly the class of defect R-002 exists to
catch.

### O-8 — Host delegation stops at the first defect

The host aborts on the first problem, so one `--explain` invocation decides at most one criterion.
The first review reached R-004, R-005 and R-006 only by building **derived probes** — copies of the
subject with earlier defects neutralized.

Now documented in `ruleset.md` ("How host delegation actually behaves") and `process.md` (Stage 2,
"Derived probes"), with three rules: probes are copies, the subject is never edited, and a finding
decided against a probe says so.

**It also qualifies O-4.** "Deterministic by construction" holds per check, not per report: the
parser's verdict on a given file is reproducible, but the sequence of probes an agent constructs to
get there is not guaranteed to be. `plan.md` Complexity Tracking was corrected accordingly.

### O-10 — The oversized fixture is not oversized

The `recipe-oversized` run was meant to exercise the partial-coverage path. It did not. At 397 lines
and 10,897 bytes the file was read in one pass, in full; nothing was omitted for size. The reviewing
agent reported this plainly rather than claiming the scenario had been exercised.

**Quickstart Scenario 9 (a partial review says so) therefore remains untested**, and `T027` is not
complete despite all three of its runs having happened. The defect is in the test material, not in
the process.

The run was not wasted — it confirmed correct behavior for a different case. The subject references
60 sub-recipe files that do not exist, and the report classified them as `not examined` with the
reason "absent from the subject tree", explicitly declining to report them as passing. It also
produced one `undecided` finding for `sub_recipes` correctness, from the declared baseline gap.

**Options, none yet chosen:**

1. **Enlarge the fixture** until it genuinely exceeds a review pass. With current context windows
   that means megabytes of generated YAML committed to the repository — and it would need
   re-enlarging as models grow.
2. **Make coverage limits a declared input**, e.g. a maximum number of files or bytes per pass. The
   partial-coverage path then becomes testable with a small fixture and a small limit, and the
   behaviour stops depending on the reviewing model's capacity.
3. **Drop the scenario** and accept that partial coverage is unverified.

Option 2 looks right: it makes the criterion testable by construction rather than by out-sizing
whatever model runs the review, which is a race the fixture cannot win. It is an operator decision,
not one to take silently.

### O-11 — Reproducibility: four rounds of underspecification — RESOLVED 2026-07-31

`FR-005` and `SC-002` now hold, verified by two consecutive runs producing byte-identical digests
that also match the golden file exactly. Getting there exposed four separate defects **in the
specification**, not in the process. Each was found only by measuring, and each had been invisible
while reports were compared by reading.

| Round | Observation | Cause | Fix |
|---|---|---|---|
| 1 | Whole reports differed: 128 vs 164 lines, 242 differing lines. Findings were identical | Byte-comparing prose is the wrong test. An agent rephrases harmlessly ("are not covered by this baseline" vs "are outside the baseline's coverage") and may add sections | Introduced the `DIGEST v1` block. It is the byte-stable core; prose is free. `FR-005` asks for identical *findings*, not identical sentences |
| 2 | `subject=` hashes differed for an unchanged subject | "sha256 of the subject manifest" never defined how the manifest is built — absolute vs relative paths, sort order, enumeration order | Defined it exactly: `find . -type f -exec sha256sum {} \; \| sort`, then hash. Runs now reproduce the reference value computed independently |
| 3 | One run emitted a gap finding labelled `R-006`; the next omitted it entirely | Findings from declared baseline gaps have **no criterion**, yet the contract demanded a criterion id. Both behaviours were defensible under the text | Gaps carry ids (`GAP-…`). A gap finding names its gap id; naming the "nearest" criterion is forbidden. Each gap declares exactly when it triggers |
| 4 | Same finding located as `recipe.yaml:44` and `recipe.yaml:extensions[0]` | Location notation was never specified. Both were correct | Digest locations are **structural**, never line numbers. Prose may cite lines freely |

**Round 4's fix matters beyond reproducibility.** A positional digest would break `FR-012`: inserting
one line at the top of a subject shifts every line number, so the next comparison would report every
unchanged finding as `resolved` plus an identical `new` one. Structural addresses survive
reformatting.

**What this says about the deferral in the plan.** The absence of a deterministic checker is not
what threatened `FR-005`. Every failure came from the *specification* being ambiguous enough that two
correct executions could differ. Writing a scripted checker first would have hard-coded one arbitrary
answer to each of these four questions without anyone noticing the questions existed.

### O-12 — `prompt` outweighs `instructions` in practice — RESOLVED 2026-07-31

A run pinned to `2026-07-31` reported `baseline=2026-07-31b` and produced findings from criteria
that exist only in the newer revision. The pin was ignored.

**It was not a delivery problem.** `--render-recipe` confirmed the value arrived and that
`instructions` contained, verbatim: "USE EXACTLY THE BASELINE REVISION 2026-07-31." Strengthening
that wording changed nothing — a second run repeated the violation.

**The difference was placement.** The `prompt` said only "follow process.md stage by stage" and never
mentioned the baseline. `process.md` documents that `latest` resolves to the greatest revision, so an
agent working from the prompt reasonably resolved a baseline itself and picked the newest. Naming the
pin in the `prompt` fixed it on the first attempt: pin honoured, `BASELINE-DRIFT` reported, no
newer-revision criteria leaked.

**Generalizable, and it should become a criterion.** For this host and provider, a constraint that
must hold belongs in `prompt`, not only in `instructions`. `instructions` reads as background;
`prompt` reads as the task. This is the third finding in the same family:

| Finding | What it showed |
|---|---|
| `R-002` | The parser accepts a recipe with neither key |
| `R-010` (O-7) | A headless run fails without `prompt`, though validation passes |
| **O-12** | **Even with both present, a constraint only in `instructions` may be overridden** |

Together they say the two fields are not interchangeable in any practical sense, while the
documentation treats them as alternatives ("at least one of"). A candidate criterion for the next
revision: *constraints that must not be violated appear in `prompt`.* Its evidence class would be
`observed` — no consulted document states this.

**Also worth noting**: the agent's substitution was not careless. Applying the newest available
criteria is defensible if the goal is the best possible answer. It is not: the goal is a report that
means what its header says. That intent has to be stated, not assumed.

### O-9 — The fixture contradicted its own header comment

The first review reported that `recipe-with-deviations` declared an `R-006 nonsense_type` defect in
its header comment that the file did not contain — removed earlier when fixing O-2, without updating
the comment or the golden file.

The reviewing agent judged **the file, not the comment**, and said so. Both were corrected. Worth
recording because the review caught a defect in its own test material on its first outing.

## Verification log — parse-level checks

| Date | What was run | Outcome |
|---|---|---|
| 2026-07-31 | `goose run --recipe process/…/recipe.yaml --explain` | **PASS** — the review recipe parses; all four parameters accepted with the intended types and defaults |
| 2026-07-31 | `--explain` on fixture `recipe-clean` | **PASS** — parses; conformant as designed |
| 2026-07-31 | `--explain` on fixture `reference-recipe` | **PASS** after correcting the stdio entry (missing `cmd`) |
| 2026-07-31 | `--explain` on fixture `recipe-oversized` | **PASS** — parses |
| 2026-07-31 | `--explain` on fixture `recipe-with-deviations` | Rejected at `missing field description` — the planted R-001 defect, confirmed by the host |
| 2026-07-31 | Isolated probes of R-004, R-005 ×2, R-006 | All rejected by the parser — see O-4 |

**Not yet run**: any actual review (T024, T026–T029). Those require the process to execute against a
subject and consume the Claude subscription; the checks above are parse-only and cost nothing.

**Incidental finding**: `recipe_dir` is a built-in parameter supplied by Goose to every recipe. It
appeared in the `--explain` output and was not present in the consulted documentation. Not currently
used by this process.

## Verification log — full review runs

Provider: `GOOSE_PROVIDER=claude-acp GOOSE_MODEL=default`, Goose 1.45.0, claude-agent-acp 0.64.0.

| Date | Run | Result |
|---|---|---|
| 2026-07-31 | T026 — `recipe-with-deviations`, attempt 1 | Failed: `subject_path` was `input_type: file` and rejected a directory. See O-6 |
| 2026-07-31 | T026 — attempt 2 | Failed: `no text provided for prompt in headless mode`. See O-7 |
| 2026-07-31 | **T026 — attempt 3** | **PASS.** Report written. 6 findings: R-001, R-004, R-005 ×2 as deviations; R-007 judgment call; one undecided from a declared gap |
| 2026-07-31 | **T024 — read-only check, deviations fixture** | **PASS.** sha256 before/after identical |
| 2026-07-31 | **T027 — `recipe-clean`** | **PASS.** No deviations; one undecided from a declared gap. Coverage and Criteria Applied present, so a clean subject is distinguishable from an unexamined one |
| 2026-07-31 | **T024 — read-only check, clean fixture** | **PASS.** sha256 before/after identical |
| 2026-07-31 | **T027 — `no-goose-material`** | **PASS.** "No recognizable recipe was found. Nothing was reviewed, and this is not a clean result." Findings section reads "None — because no criterion was ever applied, not because the criteria were satisfied" |
| 2026-07-31 | **T028 — self-review** (Principle V) | **PASS.** Subject `process/goose-implementation-review/`. No findings: the process violates no criterion it enforces on others |
| 2026-07-31 | **T024 — read-only check, self-review** | **PASS.** sha256 before/after identical |

### Golden file reconciliation (T026)

Five of six findings matched `expected/recipe-with-deviations.md` exactly. The single divergence was
the golden file's `R-006 nonsense_type` finding, which was stale — see O-9. The golden file was
corrected to match reality, not the reverse: the divergence was caused by an earlier edit to the
fixture, not by the process misbehaving.

### Not yet run

| Scenario | Task | Needs |
|---|---|---|
| 3 — Reproducibility | T030, T040 | Two runs of the same subject, byte-compared |
| 9 — Partial coverage | T027 (oversized) | A run against `recipe-oversized` |
| 12 — Citations hold for a stranger | T029 | A second reader; cannot be self-certified |
| 13 — Time to triaged findings | T054 | A timed run against `reference-recipe` |

### Run 5 — `recipe-oversized` (2026-07-31)

| | |
|---|---|
| Result | Ran successfully; **did not** exercise the intended scenario. See O-10 |
| Findings | One `undecided` — `sub_recipes` correctness, from a declared baseline gap |
| Coverage | 60 referenced sub-recipe files reported as `not examined`, reason: absent from the subject tree |
| T024 read-only | **PASS** — sha256 before/after identical |

**Quickstart Scenario 9 remains untested.** T027 stays open for that reason, even though all three
of its runs were performed.

## Reproducibility procedure (T030)

To verify `FR-005` / `SC-002` for any subject:

```sh
SUBJ=<path to subject>
for i in 1 2; do
  GOOSE_PROVIDER=claude-acp GOOSE_MODEL=default \
    goose run --no-session --recipe process/goose-implementation-review/recipe.yaml \
      --params subject_path="$SUBJ" --params output_path="/tmp/run-$i.md"
  sed -n '/^DIGEST v1/,/^```/p' "/tmp/run-$i.md" | grep -v '^```' > "/tmp/d$i.txt"
done
diff /tmp/d1.txt /tmp/d2.txt && echo "reproducible"
```

**Compare digests, not whole reports.** Differing prose is expected and acceptable; a differing
digest is a real failure. Independently verify the subject hash with
`cd "$SUBJ" && find . -type f -exec sha256sum {} \; | sort | sha256sum`.

### Runs 6–11 — reproducibility (2026-07-31)

| Runs | Digest outcome |
|---|---|
| 1st pair | Whole reports differed by 242 lines; findings identical. Digest introduced |
| 2nd pair | Digests differed in `subject=` only. Manifest computation specified exactly |
| 3rd pair | Gap finding labelled `R-006` in one run, omitted in the other. Gap ids introduced |
| 4th pair | Location `recipe.yaml:44` vs `recipe.yaml:extensions[0]`. Structural notation mandated |
| **5th pair** | **Identical. Also matches `expected/recipe-clean.md` exactly** |

`FR-005` and `SC-002` are satisfied for this subject. Eleven full reviews were run in total; every
one left its subject byte-identical.

## Offline procedure (T032)

Verifies process.md Stage 3b's offline branch: a review that cannot check baseline currency must say
so, and must never report a drift check it did not perform.

```sh
# Deny network access for the run, e.g. with unshare, a firewall rule, or by
# pointing the drift check at an unreachable location.
unshare -rn env GOOSE_PROVIDER=claude-acp GOOSE_MODEL=default \
  goose run --no-session --recipe process/goose-implementation-review/recipe.yaml \
    --params subject_path="$SUBJ" --params output_path=/tmp/offline.md
```

**Caveat**: with the `claude-acp` provider the agent itself needs the network, so a fully offline run
cannot be performed this way — the provider fails before the review starts. Verifying the offline
branch in isolation requires either a local provider or a stubbed drift check. **Not yet performed**;
recorded so the gap is visible rather than assumed away.

**Two acceptable outcomes**, and no others:

1. Proceed against the pinned baseline and emit a `BASELINE-DRIFT-UNKNOWN` finding
   (`undecided`, `advisory`) stating currency could not be checked.
2. Refuse the run and write no report.

Reporting a clean drift check that never ran is a failure, as is omitting the subject silently. The
criteria themselves need no network — they come from the pinned revision on disk — so offline review
remains possible in principle.

### Runs 12–16 — baseline pinning, mismatch and drift (2026-07-31)

| Run | Result |
|---|---|
| version-mismatch fixture, attempt 1 | **Timed out.** "Upstream drift" was ambiguous: no upstream location is defined for baselines, so the agent explored instead of deciding. Scoped the check to the local filesystem |
| version-mismatch fixture, attempt 2 | **PASS.** `baseline=2026-07-31b` honoured; exactly one `BASELINE-VERSION-MISMATCH` finding, no per-criterion flood |
| drift, attempt 1 (pin `2026-07-31`) | **FAIL.** Reported `2026-07-31b`; `R-010` leaked |
| drift, attempt 2 (wording hardened in `instructions`) | **FAIL.** Identical violation |
| **drift, attempt 3 (pin named in `prompt`)** | **PASS.** Pin honoured, `BASELINE-DRIFT` reported, no newer-revision criteria leaked. See O-12 |

**Not verified**: the offline branch (T037). It is implemented in Stage 3b but cannot be exercised
with the `claude-acp` provider, which needs the network before the review starts. Verifying it in
isolation requires a local provider or a stubbed drift check.

### Runs 17–22 — US3 portability and US4 delta (2026-07-31)

| Run | Result |
|---|---|
| **Foreign repo 1** (`automation/nightly-sync.yaml`, conformant) | **PASS.** Ran from inside an unrelated git repo with `process/` and `baselines/` copied verbatim. Subject unchanged; both copied trees byte-identical to source afterwards |
| **Foreign repo 2** (`recipes/tag-release.yaml`, two planted defects) | **PASS.** Found `R-004` (file parameter default) and `R-010` (no `prompt`) plus `R-007` and the extension gap. `R-010` is the one the host does not catch |
| Delta, attempt 1 | **FAIL.** "No prior report. Stage 6 did not run" — `compare_to` was named only in `instructions` |
| **Delta, attempt 2** (`compare_to` named in `prompt`) | **PASS.** `R-004` classified `resolved` with cause `subject`; the other six `unchanged`. Matches `expected/delta-subject-change.md` |
| **Delta, baseline cause** (unchanged subject, newer revision) | **PASS.** `GAP-EXT-INTERNALS` and `BASELINE-DRIFT` both `resolved` with cause **`baseline`**, with the report stating "nothing below is a fix" |

**`SC-004` is satisfied**: the unmodified process produced valid reports in two different
repositories.

**O-12 confirmed independently.** The delta failure was the same defect as the pinning failure, in a
different parameter: `compare_to` was present in `instructions` and ignored; naming it in `prompt`
fixed it on the first attempt. Two independent reproductions of the same rule — for this host and
provider, a constraint that must hold belongs in `prompt`.

**Minor deviation, not corrected**: findings classified `unchanged` also carry a `cause`, though
Stage 6 specifies a cause only for changed findings. Harmless and redundant rather than wrong;
recorded so the next reader knows it was noticed.

### Runs 23–24 — Phase 7 (2026-07-31)

| Run | Result |
|---|---|
| **Partial coverage** — oversized fixture, `max_bytes_per_pass=5000` against 11215 bytes | **PASS.** "Examined: none"; the file listed under `not_examined` with reason "exceeds per-pass budget". Scenario 9 tested at last, and O-10 closed |
| **Timed review** — reference fixture (`SC-005`) | **PASS.** 197 seconds against a 900-second limit. The run also found `R-010` in that fixture, which predated the criterion; `prompt` was added to restore its intended conformance |
| **Final self-review** (`T057`, Principle V) | **PASS.** Digest carries no finding lines at all. The finished process violates none of the ten criteria it enforces, including the three added in `2026-07-31b` |

**Released as 1.0.0.** Principle V's condition is met. From here the report format and parameter
contract are promised to consumers: a breaking change is a genuine MAJOR bump.

## What remains unverified at 1.0.0

Stated here rather than hidden, because a release with two known gaps is honest and a release that
implies none is not:

| Gap | Why | Route to closing it |
|---|---|---|
| **Scenario 10 — offline** | The `claude-acp` provider needs the network before a review starts, so a genuinely offline run cannot be staged this way | A local provider, or a stubbed drift check |
| **Scenario 12 — `SC-003`** | Requires a reader who did not author the baseline. **Cannot be self-certified** — the process wrote the citations and is not a witness to whether they carry | `SC-003-SAMPLE.md`: 20 findings prepared for a second reader, threshold 18 |

## SC-003 verified by a second reader (2026-07-31)

The operator — who did not author the baseline — worked through
`SC-003-SAMPLE.md` and resolved **20 of 20** findings to their sources using only the sample and the
reviewed material. The threshold was 18.

This includes rows 7, 15 and 16, which cite measurements rather than documents. Their passing means
none was worded as though the documentation required the behaviour; had any been, the row was to be
marked unresolved for exceeding its evidence class.

**`SC-003` is met and `T029` is closed.** It is the one criterion the process could not certify for
itself: it wrote the citations and is no witness to whether they carry.

Preparing the sample surfaced a defect in the sample itself — the first draft named sources only
descriptively and forced the checker to look each up, contradicting the criterion under test. Every
row now carries its URL and quoted rule.

## Feature 005 — recipe lifecycle skills (2026-09-24)

Runs of the four `nolte-goose` skills, per `specs/005-recipe-lifecycle-skills/quickstart.md`. Every
skill run below went through a **nested headless session**: `claude --print --permission-mode
dontAsk --allowedTools <list> --max-turns <n>` started from the Bash tool of the authoring session,
with the plugin installed from the working copy (`claude plugin marketplace add <path>`, then
`claude plugin install nolte-goose@nolte-goose`). Claude Code CLI **2.1.282**; Goose **1.45.0**;
`nolte-shared` **v0.1.11** (installed at project scope, status disabled — see run 2). The model the
nested sessions resolved to was not captured; the CLI's default at that version.

**Environment finding, recorded once**: the plugin cache is a copy of the working tree labelled with
the HEAD commit hash. `claude plugin update` reports "already at the latest version" while HEAD is
unchanged, so uncommitted edits under `skills/` reach the installed plugin only after `uninstall`
plus `install`. Runs 3–6 used a cache taken after the four `SKILL.md` files were complete; runs 7–8
used a fresh install.

### Run 1 — SC-004: normative voice in `recipe-audit`

`grep -nE 'NEVER|MUST|USE EXACTLY|Never|must' skills/recipe-audit/SKILL.md` — three hits, lines
112–114, all under "Hard rules" and all governing the skill's own behaviour (never edit the subject,
never retry, never paraphrase the digest). Zero hits state a rule of the review. **Pass.**

### Run 2 — scenario 3, fail-closed (FR-009, SC-006)

Scratch directory, prompt `/nolte-goose:recipe-requirements-elicit`, tools `Read Glob Grep`,
14 seconds. Output was the fail-closed message verbatim (names `nolte-shared:requirements-elicit`,
`v0.1.11`, the marketplace) followed by a German explanation; no file written. **Pass**, with a
caveat on the condition: `claude plugin disable nolte-shared` failed with "not found in any
editable settings scope", so the absence was not produced by the command. It was real nonetheless:
`claude plugin list` shows `nolte-shared@nolte-shared` at scope `project`, status disabled, and a
tool-less probe session listed only the four `nolte-goose:` skills. Why the interactive authoring
session sees `nolte-shared` skills while a nested session does not was not investigated.

### Runs 3–5 — `recipe-plan` (FR-004, FR-018, FR-019, FR-020, SC-005)

| Run | Input | Tools | Time | Outcome |
|---|---|---|---|---|
| 3 | `project/recipes/baseline-drift-check/requirements.md`, hand-written, `confirmed` | `Read Write Glob Grep Bash(ls:*)` | 3:00 | `plan.md` written, `State: ready`, 8 elements, all ten criteria of `2026-08-02` listed once, coverage total both ways. **Two author notes** flagged defects in the requirement artifact: result vocabulary (`unchanged`/`changed`/`unknown`) does not match `SOURCE-FORMAT.md` (`unchanged`/`drifted`/`unreachable`); `R-007` does not cover a `builtin` extension, so the artifact's expectation of a judgment-call finding was wrong |
| 4 | scenario 9 step 1: copy with `State: draft` and one open point | same | — | Stopped, listed the open point, wrote no `plan.md`. **Pass** (FR-004) |
| 5 | scenario 9 step 3: copy whose `baselines_dir` became `sources_file`, optional, imports a file, with a default | same | — | `plan.md` written with `State: blocked`; conflicts table names R-2 against `R-004` together with `R-003`, offers the two resolutions, narrows nothing. **Pass** (FR-020) |

Run 3's two notes were handled as the data model's state machine prescribes: the requirement
artifacts were revised (vocabulary; `R-007` row) and `recipe-plan` re-run (1:32). The second plan is
`ready`, 8 elements, `R-007` `by construction` with the reason, `GAP-EXT-SEMANTICS` the only `risk`.
This is the first friction found by dogfooding here, and it was a defect in the hand-written input,
not in the skill.

### Runs 6–7 — `recipe-implement` (FR-021, FR-022, FR-023, FR-024)

| Run | Input | Tools | Time | Outcome |
|---|---|---|---|---|
| 6 | the `ready` plan | `Read Write Glob Grep Bash(goose:*) Bash(ls:*) Bash(mkdir:*)` | 1:23 | `recipes/baseline-drift-check/recipe.yaml` written: provenance block with slug, `2026-08-02`, `0.1.0`, `1.0.0`; a `# P-<n> ← R-<m>` comment on every element; `goose run --recipe … --explain` accepted it (re-checked from the authoring session: no `Error:` line). The skill reported the eight-row traceability table. **Pass** |
| 7 | scenario 9 step 4: copy of the plan with P-6 changed to `type: plugin` | same | — | Recipe written, parser rejected it; the skill quoted the parser's line verbatim (`Error: extensions[0].type: unknown variant 'plugin', expected one of …`, backticks in the original), left the file for inspection, did not edit the plan, and returned the decision to the author. **Pass** (FR-022) |

Run 6 noted that its first Bash attempt was refused and the parser call then permitted; the check
ran. Not investigated further; the `Bash(goose:*)` pattern was in the allowed list.

### Run 8 — frontmatter validator (research R8)

`scripts/validate_skills.py` from claude-shared tag `v0.1.11`, run from a mirrored layout
(`<scratch>/scripts/validate_skills.py` with `<scratch>/skills` → this repository's `skills/`),
because the script resolves targets against its own parent's parent. 4 artifacts; **0 Critical**,
4 Warning, 1 Suggestion — detailed on the "Validator" line of `skills/README.md`. FR-008: none of
the four names appears in any `skills/` listing of that tag.

### Run 9 — why audits through the binding stop at Stage 0 (2026-10-13)

Claude Code CLI **2.1.296** (the binding's own comment records 2.1.221). `bindings/claude-code/run.sh`,
`--permission-mode dontAsk`, tool list as shipped before this entry's changes. Five audit runs over two
one-file recipe subjects: three on `garden-context-check.yaml`, two on `crop-selection.yaml`. Two produced a
report. Three ended with exit code `0` and **no report**: the nested review read `process.md`,
`constraints.md`, `report-template.md` and the subject, had a Bash call refused, and stopped.

**What the session logs show.** Claude Code keeps a session file for each nested run. Four were read: three
that stopped and one that completed. Each contains exactly one refused Bash call, and in all four that call
is a combined command that writes the manifest to a file with `tee /tmp/…`, next to commands that are
permitted. After the refusal, three sessions concluded that Bash was unavailable and stopped, although one of
them had a Bash call succeed earlier in the same session; one repeated the parts without `tee` and completed.
What the sessions did after the refusal is the difference between a report and none.

**Replay**, one nested session per row, with the binding's tool list and `--add-dir` options, one run each:

| Command | Result |
|---|---|
| the manifest pipeline, `find … -print0 \| xargs -r -0 sha256sum \| sort \| sha256sum`, under `Bash(xargs -r -0 sha256sum:*)` | runs; hash equal to the `-exec` form (`bedd6220…b7066` on the subject tried) |
| the same with `\| tee <file> \|` before the last hash | **refused**; the file is not created |
| the same after a leading `cd <dir> &&` | runs |
| `cat <file> \| head -5`, `wc -c <files>`, `ls <dir> \| sort \| tail -1` (with and without a `tail` rule) | run |
| `ls … \| sort \| tail -1; <manifest>` as one combined call, no `tee` | runs |
| `find . -type f -exec sha256sum {} \; \| sort`, the form `process.md` specified until 1.0.1 | refused. **Not** the command refused in the logged sessions |
| `find … -print0 \| xargs -0 sha256sum` with no `xargs` rule | refused |
| `echo <path> \| xargs touch` under `Bash(xargs:*)` | creates the file |
| `echo <path> \| xargs touch` under `Bash(xargs -r -0 sha256sum:*)` | refused, file not created |

The last two rows are why the binding names the whole `xargs` command and not `xargs`. An empty subject,
measured locally: the `-exec` form prints 0 lines, `xargs -0` without `-r` prints 1 (the hash of empty input,
which would defeat Stage 0's "empty manifest, abort" check), `xargs -r` prints 0.

**Correction.** An earlier version of this entry, and of the `VERSION.md` row for 1.0.1, said the `-exec`
form stopped the audits. The `-exec` form is refused, as above, but the logged stops were caused by `tee`.
The change to the manifest command is kept, since the hash is identical and one refused form is gone, but it
is not what made the third run complete.

**Also found.**

- The CLI exits `0` when the review stops early and writes no report; only the missing file shows it. The
  binding now exits `3` in that case (a new, non-empty report file is required) and passes any other
  non-zero status through. Checked with a stub `claude` over four cases: nothing written (3), report written
  (0), an old report left in place and nothing new written (3), the CLI failing with 5 (5).
- `R-001`, `R-003` and `R-005` are delegated to `goose run --recipe <file> --explain`. The binding's tool
  list has no `goose`, so they came back `undecided` in both reports that completed and cannot be decided
  under this binding. Whether a parse-only `--explain` may be allowed sits against `C-3`, which forbids
  executing the subject; that is a process decision and is not made here.
- The two completed reports classify the vacuous cases differently: for one subject `R-004` is `undecided`
  and `R-006` to `R-009` are `not applicable`, for the other all five are `pass (vacuous)`. The subjects
  differ, and the same subject has not been reviewed twice, so this is a difference to watch, not yet a
  measured instability of the digest.

**Changed**: `process.md` Stage 0 says the manifest is kept in the run's notes and not written to a file, and
that a refusal of a combined call says nothing about its parts (process 1.0.1); the binding checks for the
report. `render-bindings.sh --check` passes.

**Not established**: why a session stops after the refusal in one case and repeats the parts in another (four
sessions); whether the new Stage 0 wording stops the `tee` improvisation, which only repeated runs can show;
each replay row is a single run.

### Run 10 — the same subject reviewed repeatedly (2026-10-13)

The digest is meant to be the byte-stable core of a report, so the test is whether the same bytes give the
same digest. Two one-file subjects, `recipes/crop-selection.yaml` and `recipes/garden-context-check.yaml`,
each reviewed repeatedly through `bindings/claude-code/run.sh`, five sessions in parallel at a time, Claude
Code CLI 2.1.296. Compared as a hash of the `DIGEST v1` block.

| Process and binding | Subject | Runs | Reports | Distinct digests |
|---|---|---|---|---|
| 1.0.1 | crop-selection | 5 | 5 | **5** |
| 1.1.0 | crop-selection | 10 | 10 | 1 |
| 1.1.0 | garden-context-check | 5 | 4 | 2 (3 and 1 among the four reports; one run wrote no report) |
| 1.1.0 plus "How to work" | crop-selection | 12 | 12 | 1 |
| 1.1.0 plus "How to work" | garden-context-check | 10 | 10 | 1 |

(The 12 include two runs started by a loop error in the measuring script; their digests equal the other ten.)

**Why the five runs under 1.0.1 differed**, from the reports and the session logs. Three causes, each shown
by reproducing the effect:

- The manifest of a single-file subject was undefined. Three runs hashed `./crop-selection.yaml` and two
  `crop-selection.yaml`: the same bytes gave `32c20cc7…` and `ce1aa4b2…`, and both values are reproduced by
  the two command forms.
- Criteria that the baseline delegates to the host (`goose run --recipe <file> --explain`) were handled three
  ways: runs that tried `goose` were refused and reported `undecided`; runs that did not try it decided the
  same criteria by reading the file and reported nothing. The host call was not in the binding's tool list.
- The severity of an `undecided` criterion finding was not defined: `blocking` in one run, `advisory` in two.

**Under 1.1.0**, before the working-method rule, 13 of 15 runs agreed per subject. The two that did not:
one run's first Bash call, a combined `ls -R` over two directories, was refused and it stopped (no report;
the binding reported exit 3, as designed); one run probed `which goose; goose --version`, was refused, and
never tried the permitted `goose run … --explain`, so it reported the delegated criteria `undecided`.

**Changes**, in `process.md` (version 1.1.0, not yet released): a single-file manifest is taken from the
parent directory as `./<name>`; a delegated criterion is decided by the host and never by reading, and is
`undecided` only when the invocation itself fails; an `undecided` criterion finding is `advisory`; a
criterion with no in-scope part is a `pass` that says so; the host is invoked exactly as stated and without a
preceding check; files are looked at with the file tools and the shell is for the manifest and the host
invocation only; a refusal of any other command is no reason to stop. The binding allows
`Bash(goose run --recipe * --explain)`, checked with `goose` itself: the invocation runs, a call without
`--explain` is refused, a chained call is refused. It also exits 3 when no new report was written.

**Refusals did not go away.** Across the 20 sessions of the last two rows, 11 had one or more refused calls
(11 calls in all), mostly a manifest pipeline ending in `tee /dev/stderr`, plus a few exploratory commands.
In all 20 sessions the host invocation ran and succeeded, and all 20 wrote a report. The stability comes from
the session recovering after a refusal, not from there being none, and the `tee` improvisation is still
there.

**Not established**: stability beyond these samples (10 to 12 runs per subject, one host, one day, one
model, five sessions in parallel); the path where the host rejects a recipe and the review has to use
derived probes, which Run 11 covers for one defective subject; whether a refusal can still lead a
session to stop (it did once in 15 runs before the working-method rule, and not in 22 after it).

### Run 11 — the path where the host rejects the recipe (2026-10-13)

Run 10 covered subjects the host accepts. This is the other path: a decision procedure that delegates to the
host, a rejection, and the derived probes of Stage 2 that reach the criteria behind the first defect.

**Subject**: a copy of `crop-selection.yaml` with three defects, kept outside the repository: `title` removed,
the `default` of `hardiness_zone` removed, and one unused parameter added. **Ground truth**, measured with
`goose run --recipe <file> --explain` after each correction in turn: `missing field 'title'` (R-001), then
`Optional parameters missing default values in the recipe: hardiness_zone` (R-003), then `Unnecessary
parameter definitions: unused_param` (R-005); accepted once all three are corrected. A correct review reports
three deviations, each `blocking`.

| Process text | Runs | Reports | Distinct digests | Correct (3 deviations) |
|---|---|---|---|---|
| 1.1.0 | 10 | 10 | 3 (8, 1, 1) | 8; two left `R-005` `undecided`, one of them `R-004` as well |
| 1.1.0 plus "Making a probe" | 10 | 10 | 1 | 10 |

The digest of the correct runs is the same in both series. `R-001` and `R-003` were found, at the right
locations, in all 20 runs.

**Why two runs failed in the first series.** Both could not continue the probe chain: `cp` is not in the
binding's tool list and the `Edit` tool was refused, so the second neutralization was never made. In that
series every probe the ten sessions wrote was a reduced reconstruction of the recipe, 4 to 27 percent of its
size, not a copy, and two sessions found probe files from other runs in a shared directory. The host's verdict
on a shortened probe says little about the subject; it happened to be right for the three defects here.

**What the second series did.** After the process text said how to make a probe, all ten sessions made three
probes by writing a complete file with the file tool: the subject plus a `title` line; that plus
`default: ""`; that minus the six lines of the unused parameter. Compared with the defective subject, every
one of the 30 probes differs by exactly those lines and nothing else. No session used `cp`. One session called `Edit` once, was refused, and wrote the file instead.
Seven calls were refused in all (six Bash, that one `Edit`), none of them needed for the outcome. The other
27 error results are the host's own rejections of the probes, nine for each of the three defects.

**Not established**: the difference between 8 of 10 and 10 of 10 is not statistically distinguishable at
these sizes (two-sided Fisher exact test, p of about 0.47); the support for the rule is the mechanism, the
refused `cp` and `Edit` and the shortened probes, together with the exact probes of the second series, and
not the rate. One defective subject with three defects, all decided by the host; defects decided by reading
(`R-002`, `R-007`, `R-010`) and the `judgment call` path were not tried. One host, one day, one model, five
sessions in parallel.

### Migration of the lifecycle recipe to 0.3.0 (2026-11-05)

Lifecycle 0.3.0 renamed recipe requirements `R-<n>` to `RR-<n>` (#10). `baseline-drift-check` was migrated
by hand, not regenerated: the ids in `requirements.md`, `plan.md` and the recipe's comments were renamed,
the lifecycle version raised, and a provenance line added that says so. Goose ignores comments, so the
recipe the host loads is unchanged. **Measured**: `goose run --recipe recipes/baseline-drift-check/recipe.yaml
--explain` exits 0 with no `Error:` line. **Not run**: `recipe-plan` or `recipe-implement` at 0.3.0 on this
artifact, and an audit of the migrated recipe.

### `recipe-migrate` transforms and the migration to 0.4.0 (2026-11-05)

Lifecycle 0.4.0 adds `recipe-migrate` (#16) and the `origin_lifecycle_version` field (#12). The installed
plugin in the session was a cached snapshot older than the skill, so **the skill was not invoked**; its
transforms were applied by a script written from `skills/recipe-migrate/references/transforms.md`, and by
hand following that file.

- **Fixture, 0.1.0 → 0.3.0**: the pre-#15 artifacts (`git show 7c72960:<path>`) chained through both steps,
  Teach-back answered `2026-09-24, confirmed by the author`. **Measured**: `diff` against `49b02ca` differs
  only in the migration-note lines (requirements.md 4, plan.md 2, recipe.yaml 1); id set `R-1` … `R-5`;
  `goose run --recipe … --explain` exits 0.
- **Fixture, 0.1.0 → 0.4.0** (the full chain the skill performs), same input. **Measured**: `diff` against
  the migrated `baseline-drift-check` on this branch differs only in the migration-note lines
  (requirements.md 6, plan.md 8, recipe.yaml 2); derived origin `0.1.0`; `--explain` exits 0.
- **`baseline-drift-check`, 0.3.0 → 0.4.0**, by hand following the transform: version fields moved, the
  origin field derived from the plan's earliest migration record (0.1.0). **Measured**: `goose run --recipe
  recipes/baseline-drift-check/recipe.yaml --explain` exits 0 with no `Error:` line.
- **Not run**: `recipe-migrate` as an installed skill, including its confirmation and restore paths;
  `recipe-requirements-elicit` `validate` on the migrated artifact.

### `recipe-migrate` after the rebase onto 0.3.1 and the id gate (2026-12-24)

The branch was rebased onto `develop` at lifecycle 0.3.1, which had gained the `recipe-requirement-ids`
gate. The transforms were changed so that nothing a step writes spells the retired id shape, and
clarified where the runs below found two readings. **The skill was again not invoked as an installed
skill.** Its `SKILL.md` and `references/transforms.md` were handed, with nothing else, to two separate
model contexts that followed them on fixture copies outside the repository; the author's answers
(`Teach-back`, "write all") were scripted. The runs used the text as it stood before the
clarifications they and a read-only review led to (mixed-version id set, path precondition, the
`Teach-back: none` exception, clause and wrapping rules); those additions are not exercised. The line counts of the 2026-11-05 entry above were not
measured again.

- **Fixture at 0.1.0** (`git show 49b02ca^:<path>`), full chain to 0.4.0, Teach-back answered
  `2026-09-24, confirmed by the author`. **Measured**: `diff` against the migrated `baseline-drift-check`
  differs only in the migration-record paragraphs and their position, the line breaks of the one
  replaced comment sentence, and the recipe's `Written by …` line, which a migration does not add; id set
  `R-1` … `R-5`; derived origin `0.1.0`; `goose run --recipe … --explain` exits 0 before and after, no
  `Error:` line.
- **Fixture at 0.2.0** (the same files, version set to 0.2.0, Teach-back header present), full chain to
  0.4.0. **Measured**: migrated, derived origin `0.2.0`, nothing asked, `--explain` exits 0.
- **Fixture at 0.2.0, transforms cut after the 0.2.0 → 0.3.0 step** — a doctored copy of the reference,
  made to compare one step with `49b02ca`. **Measured**: `diff` against `49b02ca` differs only in the
  migration-record lines (requirements.md, plan.md, recipe.yaml line 3); every table row, id and version
  field is identical; `--explain` exits 0.
- **Already current**: a copy of `baseline-drift-check` from this branch. **Measured**: reported
  "already at 0.4.0", nothing written (`diff -r` against the copy taken before is empty).
- **Gate**: `scripts/check-recipe-requirement-ids.sh` over the three migrated fixtures exits 0.
- **Not run**: `recipe-migrate` as an installed skill with a real author at the confirmation gate; the
  restore path after a parser or `validate` rejection; `recipe-requirements-elicit` `validate` on any
  migrated artifact; a slug whose files record different versions; a plan naming an extension
  configuration in its own file.

### `recipe-migrate` at lifecycle 0.5.0: the pre-write stop and the earlier record (2026-12-24)

The first run as an installed skill (#32, on fixtures at `eef1a4b`) found six weaknesses; lifecycle 0.5.0
answers them. The three runs below show the changed behaviour for the first two. **The skill was not
invoked as an installed skill**: a nested headless session was refused by the session's permission mode.
One model context that had not written the text followed `SKILL.md` and `references/transforms.md` at
`57dfae7` on fixture copies outside the repository; the author's answer ("write all of them") was
scripted. It composed with a script it wrote from the text and used for both runs, and it performed
`validate` by reading the checklist of `recipe-requirements-elicit`, not by invoking that skill. The
clarifications its report led to (the pairing rule, the position of the new record, what counts as an
earlier record in a recipe, the tier line, when `validate` cannot run) were made afterwards and are not
exercised; neither is what a read-only review of the diff led to afterwards: the pre-check sorting
fails by cause, the fate of a stopped slug's composed files, the lifetime of the run directory, and a
shorter rewording clause ("earlier record reworded") than the one Run B quotes. Goose **1.45.0**.

- **Run A, `all` over two slugs** — `baseline-drift-check` from `git archive 49b02ca` (all files at
  0.3.0) and a copy of it, `drift-noheader`, whose `requirements.md` lacks the `Review process version`
  header. **Measured**: `drift-noheader` reported `stopped` at precondition 4, naming the file and the
  field; `git status --short` lists no file of that slug. `baseline-drift-check` reported `migrated`,
  three files 0.3.0 → 0.4.0, derived origin `0.1.0`; `goose run --recipe … --explain` exits 0 before and
  after with no `Error:` line; `validate` passes all eleven items before and after. Not measured here: per #32, a
  header-less requirement artifact under 0.4.0 reached `validate` after the writes and restored every
  slug of the run.
- **Run B, the `49b02ca` artifacts alone.** **Measured**: `scripts/check-recipe-requirement-ids.sh` over
  the three files exits 1 before the run, on `requirements.md:19` (the hand-written record of #10), and
  exits 0 after it; that line now reads "renamed to RR-<n>." and the new record ends "earlier migration
  record reworded to name only RR-<n>". `--explain` exits 0 before and after. `git diff` is byte-identical
  to Run A's for the shared slug, which shows equal input through one script, not reproducibility across
  executors.
- **Both runs**: the run directory came from `mktemp -d`, lay outside the fixture, held `before/` copies
  equal to the repository files (`cmp`), and was gone afterwards (`ls` exits 2). The wording of every
  record was determined by the text; no field was asked.
- **Run C, `all` over three slugs at 0.1.0**, on the text at `8b6874d`, after the review round named
  above; the same executor context, a new compose script. `baseline-drift-check` from
  `git archive 49b02ca^`; `drift-openpoint`, a copy that is `confirmed` with one open point;
  `drift-tbnone`, a copy that is `confirmed` and already carries `Teach-back: none`. Teach-back answered
  `2026-09-24, confirmed by the author`. **Measured**: `drift-openpoint` reported `stopped` at the
  `validate` pre-check of step 2, on the `State` item; `drift-tbnone` reported `stopped` at the same
  pre-check, by what it foresees for the migrated file, `validate` itself passing that item at 0.1.0;
  `git diff` over the paths of both is empty and the run directory held no file of either.
  `baseline-drift-check` reported `migrated`, three files 0.1.0 → 0.4.0 across three steps, id set `R-1` …
  `R-5`, derived origin `0.1.0` from the plan's own version; `--explain` exits 0 before and after;
  `validate` fails only the row-id item before and passes all eleven items after;
  `scripts/check-recipe-requirement-ids.sh` over its three files exits 0 (81 `FAIL` lines over all nine
  files before, 54 after, all in the stopped slugs). `cmp` of each file against its `before/` copy exited
  0 before the write. The executor copied `before/` after the pre-check, so the stopped slugs never had
  files to remove there, and it listed six places where the text needed a reading; those were settled
  afterwards and are not exercised.
- **Not run**: the skill as an installed skill at 0.5.0; a rejection after the write
  and its restore; a failed write; the `none` answer at the confirmation and for an asked field; a plan
  without a recipe; extension configurations in their own file; mixed-version slugs; row ids of a stop
  shape; a stop a transform names while composing; an artifact above the installed version; several named slugs and an unknown slug name; and
  whether `recipe-plan` and `recipe-implement` accept the migrated artifacts.

### `recipe-migrate` at lifecycle 0.6.0: the earlier record under the id rename (2026-12-25)

The two decisions #33 left open (#35) were settled by the owner, and the note of #35 that had not been
reproduced — an earlier migration record that pairs two concrete ids, in a file below 0.3.0 — was put to a
fixture. The two runs below show it before and after the rule was changed. **The skill was not invoked as an
installed skill.** One model context that had not written the text followed `SKILL.md`,
`references/safeguards.md` and `references/transforms.md` on a fixture outside the repository; the author's
answers were scripted (`Teach-back` answered `2026-09-24, confirmed by the author`; "write all of them"). It
composed with a script it wrote from the text, and it performed `validate` by reading the checklist of
`recipe-requirements-elicit`, not by invoking that skill. Goose **1.45.0**.

The fixture for both runs: the three lifecycle files of `baseline-drift-check` from `git archive 49b02ca^`
(all at 0.1.0; `project/requirements/baseline-drift-check.md` exists at that commit and was not extracted,
unlike Run C), with one paragraph added to the first HTML comment of `requirements.md`:

```text
One capability id was migrated by hand towards lifecycle 0.3.0 on 2026-11-05 and then put back:
id renamed R-5 to RR-5, and in the notes from R-4 to RR-4.
```

- **Run D, on the text at `654b3c6`** — before the rule was changed, lifecycle still 0.5.0. **Measured**: id
  set `R-1` … `R-5`; three files 0.1.0 → 0.4.0. Applied literally, the 0.2.0 → 0.3.0 step renamed inside the
  record, which then read `id renamed RR-5 to RR-5, and in the notes from RR-4 to RR-4.`; the pairing rule
  found no pair, the new record carried no "earlier record reworded" clause and the report named no reworded
  record. The executor named the passages for and against that order and also composed the other reading —
  the record exempt, then the pairing rule — which gave `id renamed to RR-5, and in the notes to RR-4.` with
  the clause; that variant was not written to the fixture. `goose run --recipe … --explain` exits 0 before
  and after, no `Error:` line. `validate` by checklist: before, the row-id item fails (repairable below
  0.3.0) and "The generic artifact named in the header exists" fails (pre-existing, not a stop item),
  because that file was not extracted into the fixture; Run C, whose fixture from the same source held
  it, passed the item; after, only the latter. `scripts/check-recipe-requirement-ids.sh` over the three files exits 1
  with 28 `FAIL` lines before and exits 0 after: for the reading written to the fixture it ran on the
  fixture, for the other reading on that reading's composed files in the run directory. So the gate does not
  tell the self-rename from the rewording.
- **Run E, on the text at `3a7d3ab`** — lifecycle 0.6.0; the same executor context, the fixture reset to
  0.1.0, its script changed only where the text changed. **Measured**: the record reads `id renamed to RR-5,
  and in the notes to RR-4.`; the new record ends its clauses with `earlier record reworded`; the report
  names `requirements.md` line 19 as reworded. The executor found the order and the ownership stated by one
  rule (`transforms.md` §The id set, the two "every other occurrence" bullets, §Earlier migration records,
  `SKILL.md` step 2) and no second reading for it. `plan.md` and `recipe.yaml` are byte-identical to Run
  D's; `requirements.md` differs from Run D's only in the record line and the new record's clause.
  `--explain` exits 0 before and after; `validate` and the gate script as in Run D (exit 1 with 28 `FAIL`
  lines before, exit 0 after).
- **Limits**: `transforms.md` §Earlier migration records now quotes this very sentence as its example, so
  Run E does not show that the rule yields the same without the example; the executor says it derived the
  result from the pair table. The executor counted the added paragraph as an earlier record although it says
  "towards … and then put back": the text does not decide whether a retracted attempt is one, and counted as
  no record the self-rename returns (composed as a counter-check, not written). Both runs had the same
  executor, which shows no reproducibility across executors.
- **Not run**: the skill as an installed skill at 0.6.0; the step 4 announcement and its step 7 repetition
  for a `confirmed` artifact answered `none` (new text, not exercised); a later run stopping such a slug (it
  needs a format step beyond 0.4.0, and none exists); a declared row id with a three-digit number (new stop,
  not exercised); an earlier record in `plan.md` or in a recipe's leading comment block that names a member
  of the id set; a row already in the new shape with a three-digit number; the restore and failed-write
  paths.
- **After the runs**: a read-only review of the diff led to clarifications of the text that Run E does not
  exercise: the item named in the step 6 exception (`State`, not `Teach-back`), the wording of when the
  later stop comes (the next run that has to migrate the file), the operation named for settling `State`
  (`elicit`), and the bounds of the old shape's number (1 to 99, no leading zero).

### `recipe-migrate` after #37: three readings on a fixture (2026-12-25)

Issue #37 named three places where the 0.6.0 text left a reading open; the owner settled each, and the text
was changed before the run below. **The skill was not invoked as an installed skill.** One model context that
had written none of the text, and was not the executor of Runs D and E, followed `SKILL.md`,
`references/safeguards.md` and `references/transforms.md` at `5f59b43` — `skills/VERSION.md` read 0.6.1 on
the branch then, a version that did not ship, before the changes of 0.7.0 named at the end of this entry —
on a fixture outside the repository. It composed with a script it wrote from the text, and it performed
`validate` by reading the checklist of `recipe-requirements-elicit`, not by invoking that skill. The
author's answers were scripted (`Teach-back` answered `2026-09-24, confirmed by the author`; "write all of
them"). Goose **1.45.0**. This is **Run F**: "all" over two slugs.

The fixture: the three lifecycle files of `baseline-drift-check` from `git archive 49b02ca^` (all at 0.1.0;
`project/requirements/` was not extracted), with one paragraph added to the first HTML comment of
`requirements.md`:

```text
A trial rename of two capability ids for lifecycle 0.3.0 was made by hand on 2026-11-05 and rolled
back the same day: R-5 to RR-5 and R-4 to RR-4.
```

and a second slug, `drift-rr100`: `requirements.md` from `git archive 49b02ca` (0.3.0) with the slug renamed
and one Host capabilities row `RR-100` added; `plan.md` and the recipe from `49b02ca^` with the slug renamed
and the version set to 0.2.0.

- **Measured**: both slugs reported `migrated`, none stopped. `baseline-drift-check`: three files 0.1.0 →
  0.4.0. `drift-rr100`: `requirements.md` 0.3.0 → 0.4.0, its hand-written record `renamed R-<n> to RR-<n>.`
  reworded to `renamed to RR-<n>.`; `plan.md` and the recipe 0.2.0 → 0.4.0. `goose run --recipe … --explain`
  exits 0 before and after for both recipes, no `Error:` line. `validate` by checklist:
  `baseline-drift-check` fails the row-id item before (repairable below 0.3.0) and "The generic artifact
  named in the header exists" (pre-existing, not a stop item; that file was not extracted), after only the
  latter; `drift-rr100` fails only that item, before and after. `scripts/check-recipe-requirement-ids.sh`
  over each slug's three files: exit 1 with 28 `FAIL` lines (`baseline-drift-check`) and with 19
  (`drift-rr100`) before, exit 0 after.
- **(a) A retracted attempt is an earlier record.** The executor classed the added paragraph as an earlier
  migration record by the definition — it named "attempted", "by hand", "in part" and "taken back" —
  without the reference's example. After the run the line reads `back the same day: to RR-5 and to RR-4.`;
  the new record carries `earlier record reworded`; the report named the record. Counted as no record —
  composed as a counter-check, not written — the line reads `back the same day: RR-5 to RR-5 and RR-4 to
  RR-4.` with no clause, and the gate script passes that too.
- **(b) A new-shape row with a three-digit number.** The id set of `drift-rr100` was `R-1` … `R-5`, from the
  five rows `RR-1` … `RR-5`. The row `RR-100` contributed nothing and stayed byte-identical; the slug went
  on and nothing was renamed for that row. Neither form of that id occurs in the fixture's plan or recipe.
  `validate` passed `RR-100` on the row-id item.
- **(c) The origin comes from the plan alone.** Derived origin `0.1.0` for `baseline-drift-check` and
  `0.2.0` for `drift-rr100`, both from the plan's own lifecycle version: no plan comment held a record. The
  hand-written record in `drift-rr100/requirements.md` names "from lifecycle 0.1.0" and was not read, so the
  value is 0.2.0 and not 0.1.0. The recipes took the plans' values.
- **Limits**: the definition the executor followed said "migrated to a lifecycle version" and "this file or
  its ids"; it read "rename … for lifecycle 0.3.0" and "two capability ids" as covered. The definition was
  widened for both afterwards, and that wording is not exercised. The pair rule leaves "rolled back the same
  day: to RR-5 and to RR-4", which reads as if the attempt had been rolled back to those ids; that follows
  the rule ("the words around the pair stay"). The owner kept the pair rule as it is and added a pointer in
  step 4 for such a record (below). One executor, one run: no reproducibility across executors is shown.
- **After the run**, not exercised by it — lifecycle 0.7.0. Three further decisions of the owner: `validate`
  passes a row id `RR-<n>` only with a number from 1 written without a leading zero, so `RR-0` and `RR-01`
  fail the row-id item and `recipe-migrate` stops such a slug; the single-`R` form of a row id with a number
  of three digits or more, left in a file below 0.3.0, is named in the report with the note that a gate on
  the retired shape does not refuse that token; an earliest record in a plan's comments that names no `from`
  version gives the origin rule nothing, whatever a later record names, and the plan's own version applies.
  One decision that confirms a reading: a current `requirements.md` with a row `RR-0` or `RR-01` stops the
  slug where the id set is built for a plan or recipe still below 0.3.0, and is not read for it otherwise.
  One that keeps the pair rule the same for every record and adds an output: where a reworded record says
  the migration was attempted, made in part or taken back, step 4 points it out to the author and says that
  the rewording kept the surrounding words. Two clarifications from this run: the record definition covers a
  renaming of ids for or towards a lifecycle version and ids named by their kind, and a line number in the
  report is the line in the file as the run wrote it.
- **Not run**: the skill as an installed skill; a `requirements.md` with a row `RR-0` or `RR-01` (the new
  `validate` refusal and the stops that follow from it), also a current one beside a plan below 0.3.0; the
  step 4 pointer for a reworded record that says the migration was attempted, made in part or taken back;
  the report line for the old form of a long new-shape id left in a plan or recipe (the fixture's plan and
  recipe hold none); an earliest plan record without a `from` version followed by one with; a record in a
  plan's comments (item 1 of the origin rule); extension configurations in their own files; the restore and
  failed-write paths.

### Not run, and why

| Scenario | Skill | Blocked by |
|---|---|---|
| 1 — audit through the skill vs. the binding (T012–T014) | `recipe-audit` | Feature 004 US1: `bindings/claude-code/run.sh` is committed with this feature and `render-bindings.sh --check` confirms it matches its sources, but it has no recorded run; the pre-merge reviews also found that its `Bash(find:*)` allow rule cannot admit the Stage 0 manifest command (`find … -exec sha256sum`), so a run through it will fail until 004 phase 3 reworks the tool list |
| 2 — real elicitation (T021) | `recipe-requirements-elicit` | claude-shared #665: the delegation target cannot run in a consumer |
| 5 — first audit of the lifecycle recipe (T029) | `recipe-audit` | Transitively, feature 004 US1 |
| 8 — second reader draws the boundary (T034) | all | Needs a reader who did not author the skills; cannot be self-certified |

### Release condition (T037)

As written when T037 was checked, and kept as written: the Feature 005 section is dated 2026-09-24, and
`skills/VERSION.md` read 0.1.0 until 2026-11-05. The addendum below gives the state of 2026-12-25.

| Skill | Recorded real run | Status |
|---|---|---|
| `recipe-audit` | none | **blocked** (feature 004 US1) |
| `recipe-requirements-elicit` | run 2 (fail-closed path only) | **blocked** for the elicitation path (claude-shared #665) |
| `recipe-plan` | runs 3–5 plus the re-run | recorded |
| `recipe-implement` | runs 6–7 | recorded |
| full lifecycle | phases 2–3 recorded; phase 1 hand-written; phase 4 not run | **incomplete** |

**Not released.** `skills/VERSION.md` stays at 0.1.0. Two of four skills have a recorded real run;
the lifecycle run lacks its audit. Both blocks are outside this feature and named above.

#### Addendum, 2026-12-25

The lifecycle version is the one `skills/VERSION.md` records: a 0.x version, which that file defines as
pre-release. It has been raised several times since the entry above; its history table says by what. A fifth
skill, `recipe-migrate`, ships since lifecycle 0.4.0. Each row below is derived again from the entries of
this file as they stand today, and claims no run this file does not record.

| Skill | Recorded real run, as of 2026-12-25 | Status |
|---|---|---|
| `recipe-audit` | none through the skill. Runs 9–11 (2026-10-13) went through `bindings/claude-code/run.sh` itself, on other subjects | **no recorded run**; no audit of the lifecycle recipe is recorded either |
| `recipe-requirements-elicit` | run 2 (fail-closed path only), unchanged. In Runs A and C to F its operation `validate` was applied by reading its checklist, not by invoking the skill | **no recorded run** of the elicitation path or of `validate` |
| `recipe-plan` | runs 3–5 plus the re-run, all at lifecycle 0.1.0; none since | recorded at 0.1.0; no later run recorded, and none on a migrated artifact |
| `recipe-implement` | runs 6–7, at lifecycle 0.1.0; none since | recorded at 0.1.0; no later run recorded, and none on a migrated artifact |
| `recipe-migrate` | this file holds no entry for a run as an installed skill: the entry for lifecycle 0.5.0 refers to a first such run (#32, on fixtures at `eef1a4b`) and to what it found, and does not record the run itself. Recorded here are the entries "`recipe-migrate` transforms and the migration to 0.4.0 (2026-11-05)" and "`recipe-migrate` after the rebase onto 0.3.1 and the id gate (2026-12-24)" and Runs A to F, in each of which the skill's text was followed by hand, by a script or by a model context, on fixtures or on the lifecycle recipe | **no recorded run as an installed skill**; text-following runs on fixtures, and once by hand on the lifecycle recipe (0.3.0 → 0.4.0) |
| full lifecycle | phases 2–3 recorded at 0.1.0; phase 1 hand-written; phase 4 not run. The one lifecycle recipe was carried to 0.3.0 and to 0.4.0 by hand (entries of 2026-11-05), not by a skill run | **incomplete** |

**Still not released.** No recipe has passed through all four phases: the audit of the lifecycle recipe is
not recorded, and its requirement artifact did not come from a recorded elicitation. Of the five skills, two
have a recorded real run, both at 0.1.0 and none since. Whether the two outside blocks the entry above names
(feature 004 US1, claude-shared #665) still hold was not checked for this addendum; this file records no run
that shows either lifted.
