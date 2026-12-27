# Omissions

Every stage the governing pipeline design names, and every guarantee this repository does **not**
provide, with a reason and a condition under which the omission stops being correct (`FR-030`,
`SC-012`).

**Silence is not an answer.** A stage that appears nowhere is indistinguishable from one that was
forgotten, which is why this file lists things that do not happen rather than only things that do.

## Stages

The pre-merge sequence the governing design names is checkout → provision → static analysis → test
→ package → supply-chain scan. Every one of those appears below, including the ones that do not run.

| Stage | Status | Reason | Revisit when |
|---|---|---|---|
| Checkout | **runs** | — | — |
| Provision | **runs** | The pinned toolchain, installed per job from `requirements-ci.txt` | — |
| Static verification | **runs** | — | — |
| Test (executing tiers) | **omitted** | Nothing here executes. The deliverables are Markdown and YAML, and the static tier is not the foundation *under* a test suite — it is the whole suite. An executing tier would need a program to run | The repository ships code that runs |
| Branch protection as code | **runs** | — | — |
| Release drafting | **runs** | — | — |
| Release publishing | **runs** | — | — |
| Merge automation | **runs** | — | — |
| Dependency review | **runs**, by record | No dependency manifest for shipped deliverables; the check toolchain is a pipeline input, not a product dependency (`FR-029`) | The repository ships something installable |
| License policy | **omitted**, by record | See "Supply-chain obligations" below | The repository ships something installable |
| Code-security review | **out-of-pipeline practice** | See "Supply-chain obligations" below | — |
| Release propagation | **runs and fails**: `main` does not receive the release | It starts, but its push is refused: the portfolio App lacks the `workflows` permission; see "The propagation stops at a missing permission" | `nolte/gh-plumbing#671` is decided |
| Package / build | **omitted** | Nothing is compiled or packaged. The deliverables are Markdown and YAML | The repository ships a build artifact |
| Provenance / attestation | **omitted** | No artifact is produced, so there is nothing to attest. See "Delivery guarantees that do not apply" | The repository ships a build artifact |
| Documentation delivery | **omitted** | No documentation site exists | A site is added |
| Container publishing | **omitted** | No container is produced | A container becomes a deliverable |

## Supply-chain obligations (`FR-029`)

The governing design names **three** obligations and requires each to have either a position in the
stage sequence, a declared cadence, or a recorded out-of-pipeline practice. Only the first was
recorded until now; the other two were neither run nor declared, which is the exact gap this file
exists to close.

| Obligation | How it is discharged | Why not a scan |
|---|---|---|
| Dependency vulnerabilities | Stage position — `dependency-review.yml` runs on every pull request | Nothing to find: no manifest declares a shipped dependency. It was not even running until 2026-08-01 — see the correction below |
| License policy | **By record, here** | Nothing is distributed as a package, so no license compatibility question arises. The only third-party inputs are CI tools, which are never redistributed |
| Code-security review | **Out-of-pipeline practice** | The owning design frames it as an operator-invoked pass over the whole codebase and declares neither a stage nor a cadence. The governing pipeline spec explicitly says a stage must not be demanded where the owning spec declares none |

**The distinction that matters**: "runs and finds nothing" and "never looked" produce the same empty
output. Dependency review is the first; license and code-security are the second, and saying so is
the point.

**Revisit when**: the repository ships something installable. All three answers change at once —
a manifest appears, licenses start propagating to consumers, and the code-security pass acquires
code to review.

### Correction: dependency review was wired but not running (2026-08-01)

The row above originally read "It runs, but has nothing to find". **That was false**, and it was
false on the day it was written. The check had never completed a single run:

```text
##[error]Dependency review is not supported on this repository.
Please ensure that Dependency graph is enabled
```

The dependency graph was disabled on this repository, so the action exited before examining
anything. Every pull request would have carried a red `review / Review` — the check is not one of the
two required contexts, so it never blocked a merge and its failure was easy to overlook.

**Found by opening a pull request, not by reading the file.** `T046` created the workflow and was
marked complete because the file existed and was correctly written. Nothing had confirmed that it
*worked*, and "the workflow exists" was silently treated as "the obligation is discharged". The
distinction between a wired check and a functioning one is the same distinction this file draws
everywhere else, and it was missed at exactly the point where it was being asserted.

**Fixed** by enabling the dependency graph (`PUT /repos/…/vulnerability-alerts`, confirmed 204).

**Note what this does and does not buy.** The check now runs and passes, but it passes *vacuously* —
there is still no manifest for it to examine. Its value is conditional: it will do real work on the
day this repository ships something installable, and until then a green `review / Review` means only
that the action started successfully.

**Revisit when**: the setting should live in a declared file rather than an API call. It is currently
repository state that no committed artifact reproduces, which contradicts the spirit of `FR-014`.
Neither the Probot settings schema nor the portfolio commons covers `security_and_analysis` today.

## Delivery guarantees that do not apply

The delivery design requires a mapping from every shipped artifact class to a stage that secures it,
plus provenance, immutability, and a rollback path over artifact versions.

**This repository ships no artifact class.** The mapping is therefore empty rather than incomplete,
and the following are not applicable rather than missing:

| Guarantee | Status |
|---|---|
| Artifact-to-securing-stage mapping | Empty — no artifact class exists to map |
| Provenance / signed attestation | Not applicable — nothing is built to attest |
| Immutability of a version reference | Satisfied trivially — the tag is the only version reference, and `FR-021` forbids rewriting it |
| Rollback by selecting an earlier version | Not applicable — nothing is consumed that could be rolled back to |
| Environment promotion | Deliberately absent; the governing design marks it optional |

**An empty mapping is a finding, not an oversight.** The design treats an artifact class with no
securing stage as a defect; it does not treat a project with no artifact classes as one. The
distinction is worth stating because the two look identical in a table.

**Revisit when**: anything here becomes installable, downloadable, or deployable. At that moment the
mapping stops being empty and every row above needs a real answer.

## Guarantees this pipeline does not make

### Transitive pinning — RESOLVED 2026-12-24, one limit remains

**The omission as first written no longer applies.** Its revisit condition — `gh-plumbing` pins its
internal references — is met at `v3.0.0`. Measured on 2026-12-24 by reading every `uses:` line of the
six shared workflows this repository calls, at the tag:

| Shared workflow | What it references |
|---|---|
| `reusable-pre-commit.yaml` | five third-party actions, each at a full commit SHA |
| `reusable-automerge.yaml` | two third-party actions, each at a full commit SHA |
| `reusable-release-drafter.yml` | two third-party actions, each at a full commit SHA |
| `reusable-release-publish.yml` | two third-party actions at a full commit SHA, and its own `actions/setup-vale` from a checkout at `job.workflow_sha` |
| `reusable-release-cd-refresh-master.yml` | two third-party actions, each at a full commit SHA |
| `reusable-dependency-review.yaml` | two third-party actions, each at a full commit SHA |

None of them calls another shared workflow, and no workflow file at the tag carries a `uses:` ending
in `@develop`, `@main` or `@master`.

**What remains:** this repository references those six workflows by the tag `@v3.0.0`, and a tag can
be moved. Only the `setup-vale` step in `static-gate.yml` names the commit
(`e8f19ca0dcab1b259c645cc18895efe5c2f51495`, which is what `v3.0.0` resolved to on the day of the
measurement). So `SC-013` holds for this repository's definitions and for the graph behind them, and
the determinism of `FR-011`/`SC-003` holds **as long as the tag is not moved**. "Fully pinned" is
still not the claim.

**Revisit when**: the six `uses:` lines name a commit SHA instead of the tag, or `gh-plumbing`
publishes a guarantee that release tags are immutable.

The old text below is kept because it was a correct measurement of `v1.1.26`.

> This repository pins every reference it owns to `nolte/gh-plumbing@v1.1.26`. **It cannot pin what
> those workflows call internally**, and they call each other with `@develop`:
>
> ```yaml
> uses: nolte/gh-plumbing/.github/workflows/reusable-pre-commit.yaml@develop
> ```
>
> Consequently `SC-013` is satisfied for this repository's definitions, and the determinism of
> `FR-011`/`SC-003` holds **against a fixed state of the shared repository**, not unconditionally.
>
> Claiming "fully pinned" would be an unsourced assertion of exactly the kind this project forbids.
>
> **Revisit when**: `gh-plumbing` pins its internal references. The fix belongs there, not here —
> vendoring the workflows to control the graph would fork mechanics that exist to be shared.

### Release propagation completing — RESOLVED 2026-08-01

**This omission no longer applies.** Its revisit condition — a portfolio App identity configured as
`PORTFOLIO_APP_ID` — was met, and the first real publish measured the difference: the
`release: published` event **did** cascade, starting the propagation workflow 17 seconds after the
flip. The old text below is kept because the reasoning was correct for the token it described.

> The release event is emitted under the workflow's default token, which by platform design does not
> trigger further workflow runs. The propagation that aligns the release-presentation branch
> therefore **will not start**.

The cascade started and then **failed**, for a reason unrelated to the omission: the shared workflow
defaults `target_branch` to `master`, and this repository's presentation branch is `main`. The API
answered `POST /repos/nolte/claude-goose/merges: 404 - Base does not exist`, an error that names the
call rather than the wrong branch and so reads like a permissions failure. Fixed by passing
`target_branch: main` explicitly.

**Two further findings from the same publish**, both about names rather than logic:

- The final step of the publish probes for a run of `release-cd-refresh-master.yml` **by that exact
  filename**. This repository called its caller `release-propagate.yml`, so the probe 404'd and
  failed the publish *after* the release had already been flipped to published — a red run over a
  successful release, which is worse than either outcome alone. The file is now named to the upstream
  convention even though this repository has no `master`.
- The drafter's `autolabeler` never runs on pull requests: `release-drafter.yml` triggers only on
  `push` to `develop`. A pull request therefore reaches the changelog without a category unless a label is
  applied by hand. `v0.1.0` needed `documentation` set manually.

### The propagation cannot reach `main`, by design

**Superseded 2026-12-26 for the shared workflow at `v3.0.0`**: it is stopped by a missing App permission,
not by the `FR-024`/`SC-008` conflict discussed below. See §"The propagation stops at a missing permission". The text below records
what was measured and concluded at `v1.1.26`.

With `target_branch: main` corrected, the propagation gets one step further and stops again:

```text
403 - Resource not accessible by integration
POST /repos/nolte/claude-goose/merges
```

~~This is not a token defect. The `default-branch-protection` **ruleset** on `refs/heads/main` carries
a `pull_request` rule and **no bypass actors**, so an API merge is refused no matter who asks.~~

**Superseded 2026-08-02 — the bypass was added and changed nothing.** The paragraph above named a
cause and, below, a preferred remedy. The remedy was carried out and the failure is byte-identical.
See §"The bypass is configured and the merge still fails".

The same rule that satisfies `SC-008` — measured earlier by a rejected direct push — does refuse a
human writing that branch. Whether it is what refuses the *workflow* is no longer established.

**Correction (2026-08-01): the conflict is narrower than stated below.** The original claim — that no
configuration satisfies both requirements as written — was too strong, and it was refuted by reading
the two requirements more carefully rather than by any new measurement. `SC-008` is scoped to a
*human* push, and `FR-013` requires only that the release automation writes `main`. A **declared**
bypass actor therefore satisfies both **as written**, and that is the model the governing spec
prescribes: `release-automation` §Version-bearing file alignment names a bypass actor for its primary
path and states the rule as *"the bypass is declared, not stolen"*.

What is missing is the entry on the ruleset, not a resolution to the wording. The two requirements,
for reference:

| | |
|---|---|
| `FR-024` | `main` is brought in line with the published release by the propagation workflow |
| `SC-008` | a direct push to `main` is rejected |

Resolving it is an operator decision about repository security, not a defect to fix in a file. Three
options, and per the correction above they are **not** equally good:

| Option | Assessment |
|---|---|
| Add the portfolio App as a bypass actor on the ruleset | ~~**Preferred.**~~ **Tried 2026-08-02, and it does not work.** Still correct in principle — it satisfies `FR-024` and `SC-008` as written — but it is not sufficient on its own. Left configured; see below |
| Have the propagation open a pull request instead of merging | Needs an upstream change — the shared workflow has no pull-request mode, at `v3.0.0` either — and sits awkwardly with `branching-model`, under which `main` is written only by release automation |
| Accept that `main` lags | Contradicts the `branching-model` MUST that `main` reflects the most recently published release. Acceptable only as an interim state, which is what it currently is |

**Left open deliberately**; `main` currently sits at an older commit than `v0.1.0`.

### The bypass is configured and the merge still fails (2026-08-02)

The recommended remedy was applied. `default-branch-protection` now carries a bypass actor, confirmed
both through the API and in the repository's Rules UI, which resolves it by name:

```json
{"actor_id": 3784868, "actor_type": "Integration", "bypass_mode": "always"}
```

Two propagation runs after that change fail with **exactly** the earlier error:

```text
POST /repos/nolte/claude-goose/merges: 403 - Resource not accessible by integration
```

**Four causes are excluded by measurement, not by argument:**

| Hypothesis | How it was excluded |
|---|---|
| No bypass actor | It is present; the Rules UI shows `nolte-portfolio-app`, *Always allow*, target `main` |
| Wrong `actor_id` kind (App ID vs installation ID) | GitHub resolves `3784868` to the App by name, so the App ID is what the field wants |
| The App lacks `contents: write` | It published `v0.1.0` and created that tag — `author=nolte-portfolio-app[bot]` |
| The merge runs under `GITHUB_TOKEN` | The `Mint App installation token` step reports `success`, and the shared workflow wires `github_token: ${{ steps.app-token.outputs.token \|\| secrets.token }}` |

**No working reference exists to compare against.** Every other ruleset in the portfolio has
`bypass_actors: []`, and `claude-shared` — whose propagation succeeds — has **no ruleset on `main` at
all**. Its success proves only that an unguarded branch accepts the merge. This repository is the
first in the portfolio to combine a governed `main` with a running propagation, so the technique that
found the last three defects (diff against a working instance) has nothing to diff against.

**The experiment that would settle it, deliberately not run**: set the ruleset to
`enforcement: disabled`, dispatch once, restore. If the merge then succeeds, the ruleset blocks
despite a correct bypass and the finding belongs upstream; if it still returns 403, the ruleset is
uninvolved and the bypass is merely harmless. **Work on the release process was paused by operator
decision before this was run.**

**Superseded 2026-12-26: this experiment is no longer the next step.** The shared workflow changed how
it writes, and the remote now names a reason of its own. See
§"The propagation stops at a missing permission".

**The bypass stays configured.** Removing it would discard a change that is correct in principle and
would have to be redone. It is recorded here because it is otherwise undeclared repository state that
no committed artifact reproduces — the same gap as the dependency graph, and `FR-014` now names that
class of gap explicitly.

~~**Revisit when**: work on the release process resumes. Start with the disabled-enforcement
experiment; every cheaper hypothesis is already spent.~~ **Superseded 2026-12-26**: it resumed. The
condition that applies now is in §"The propagation stops at a missing permission".

~~**Revisit when**: that decision is made. Note that the shared workflow merges through the API and has
no pull-request mode, so two of the three options need an upstream change.~~ **Superseded
2026-12-26**: the bypass was chosen, and at `v3.0.0` the shared workflow pushes a fast-forward where
the target allows one.

**Revisit when**: `gh-plumbing` derives the presentation branch from the repository's own default
instead of assuming `master`, or probes for the propagation workflow by the reusable it calls rather
than by filename.

### The propagation stops at a missing permission (2026-12-26)

**`main` does not receive the release while the propagation writes it by `git push` without the
`workflows` permission.** It stands at `784c1e1`; `v0.1.0` is `cb4cf07`.

Measured with run `51968675142`, a dispatch of `release-cd-refresh-master.yml` for `v0.1.0` with the
shared workflow at `v3.0.0`. That version no longer starts with `POST /merges`. It found `main` to be
an ancestor of the release commit and pushed a fast-forward with the App token. The remote refused:

```text
GH013: Repository rule violations found for refs/heads/main.
- refusing to allow a GitHub App to create or update workflow
  `.github/workflows/automerge.yml` without `workflows` permission
```

Between `main` and `v0.1.0` lie six added files under `.github/workflows/`, so every propagation of
this release meets that refusal. The `permissions:` block of a workflow has no such scope; only the
App installation can grant it.

**The refusal belongs to the push, not to the App alone.** The shared workflow has a second write
path, `POST /merges`, and that path moved workflow files with the same App: run `51946184067` in
`nolte/gh-plumbing` propagated `v3.1.0`, six workflow files among its changes, and is green. Its
`master` has no linear-history requirement and carries history of its own, the earlier refresh
merges among it, so it is not an ancestor of a tag cut from `develop` and the workflow takes the
merge instead of the push. Two things keep this repository off that path:

- The ruleset on `main` holds `required_linear_history`. The workflow reads that rule and does not
  attempt the merge; it cannot see that the App is a bypass actor. Whether GitHub itself would refuse
  the App's merge commit is not measured.
- The workflow pushes whenever the target is an ancestor of the release, and a refused push does not
  fall back to the merge (`reusable-release-cd-refresh-master.yml` at `v3.0.0`, around `:503-510`).
  `main` is such an ancestor, so dropping the rule alone changes nothing for `v0.1.0`.

That the merge call is exempt in general is not established; it rests on that run and on the
`claude-shared` observation below. Nor is it established that the merge call would succeed here once
reached: at `v1.1.26` it was refused on this `main` with the same App (`403`, cause never determined,
see "Not established").

**Do not follow the workflow's own error message here.** It names the `pull_request` ruleset rule as
the likely cause and suggests a bypass entry, which exists already. The remote's response, quoted at
the end of the same message, names the permission. The wording belongs to `nolte/gh-plumbing` and is
reported there as `nolte/gh-plumbing#671`.

**The missing permission is a recorded upstream decision, not an oversight.** The App's setup guide,
`docs/en/portfolio-app/setup.md:71` in `nolte/gh-plumbing` at `v3.0.0`, sets `Workflows` to
`No access`: "Would let the App rewrite `.github/workflows/*.yaml`. [...] Add later only if a future
reusable needs it." The propagation is such a reusable whenever a release carries workflow files.
Whether the permission is granted or the propagation gets another write path is decided there;
`nolte/gh-plumbing#671` holds the measurement and the options, among them a fallback to the merge
call when the push is refused. By the workflow's own logic that one
would also need the linear-history rule gone from `main`.

No `terraform apply` can make the grant either. `nolte/terraform-github-bootstrap` manages the App's
footprint in a repository: the `PORTFOLIO_APP_ID` variable, the `PORTFOLIO_APP_PRIVATE_KEY` secret
and the ruleset bypass. Its `docs/en/portfolio-app.md` lists the App's permissions as a manual step
in the App settings.

**What an operator does** if the decision is to grant it, outside this repository:

1. Grant the portfolio App *Workflows: Read and write*, and accept the new permission on the
   installation. The shared workflow requests its token without narrowing the permissions, so no file
   here changes. For the same reason the grant is wider than this workflow: it covers every repository
   the App is installed on and every job that mints such a token. Here those are the propagation,
   `release-drafter`, `automerge` and `release-publish`, whose checkout of `develop` keeps the token
   as its push credential.
2. Dispatch `release-cd-refresh-master.yml` again with `tag=v0.1.0`. A repeat is safe: a target that
   already has the release is not moved.

**Not established:**

- **Whether the ruleset bypass then suffices.** The remote named no `pull_request` violation, but it
  may not list every reason in one answer.
- **Whether the failures of 2026-08-01 (UTC) had the same cause.** Runs `30699545343`, `30717688010`
  and `30718092939` were recorded as `POST /merges: 403 - Resource not accessible by integration` at
  `v1.1.26`, and their logs are gone. By today's refs the same six files were in the way, and the
  table above checked only `contents: write`. Two
  observations point the other way: run `51946184067` in `nolte/gh-plumbing` moved six workflow files
  through the same merge call with the same App, and on 2026-07-14 the propagation of `claude-shared`
  changed seven workflow files on its `main` through that call, under a default token that cannot
  hold the `workflows` permission either. Neither target has a ruleset rule, so the comparison does
  not decide it.

**Revisit when**: `nolte/gh-plumbing#671` is decided. If the App installation then holds the
`workflows` permission, the next dispatch
settles the first open point.

### The publish does not read CI status

**`SC-010`'s third refusal does not exist.** The spec, and until now a comment in
`.github/workflows/release-publish.yml`, said a publish is refused when required checks on the
integration branch are red. `reusable-release-publish.yml@v1.1.26` does not check this.

Established by enumerating the workflow, not by inference. It emits fifteen `::error::` guards; the
four that can stop a run before publication all sit in the `Resolve draft` step and all concern the
draft:

| Line | Guard |
|---|---|
| 129 | no open draft exists |
| 137 | no open draft carries the requested tag |
| 143 | several drafts carry it — state is corrupt |
| 155 | the draft's target SHA is unreachable from `origin/develop` |

The remaining eleven concern version-bearing files, the HACS asset, and a post-publish sanity check.
Every `gh api`, `gh release`, and `gh run` call in the file was listed as well: none reads
`check-runs`, `commits/{sha}/status`, or any equivalent.

**What still protects a release.** Branch protection requires both contexts before a merge into
`develop`, so red code does not normally reach the branch a draft targets. That guard is real but
weaker in two ways: it is enforced at merge time rather than publish time, and it is bypassable by an
administrator — this repository's own history contains four such bypasses, each reported by the
remote as `Bypassed rule violations for refs/heads/develop`.

Note also that the draft targets `refs/heads/develop`, a moving ref, not a fixed SHA. What gets
published is whatever the branch points at when the publish runs.

**Checked again on 2026-12-26 at `v3.0.0`: the conclusion holds.** The line numbers and guard counts
above describe `v1.1.26`, but the newer file contains no read of `check-runs`, of a commit status or
of any equivalent either.

**Not verified experimentally.** Doing so requires making a required check red on `develop` on
purpose. The attempt was made and stopped, correctly, as an action that should be agreed rather than
performed unannounced. The code evidence above is complete on its own: a guard that is absent from
the file cannot fire.

**Revisit when**: `gh-plumbing` adds a status check to the publish, or this repository stops relying
on merge-time protection alone. The fix belongs upstream — a consumer cannot add a guard to a
workflow it only calls.

### The pipeline does not call the task entry point

**Recorded 2026-12-26: `FR-008` is not met literally.** It requires the pipeline to invoke each check
through the repository's declared task entry point. No CI job calls `task`. Several documents said
that CI runs `task ci` and nothing else; they were wrong and are corrected.

| CI job | What it runs |
|---|---|
| `shared / Static CI Tests` | `pre-commit run --all-files` over this repository's `.pre-commit-config.yaml`, from the pinned upstream workflow |
| `Tooled Checks` | `pre-commit run recipe-parse` and `pre-commit run prose`, by hook id |

**Why**: the shared job is the upstream workflow `reusable-pre-commit.yaml`, consumed by pinned
reference, as `FR-028` requires; here that reference is a tag. It cannot call this repository's
Taskfile. Only the tooled job could, at the price of installing `task` on the runner, and the two
jobs would then differ for no gain.

**What does hold**: each check has one definition, in `.pre-commit-config.yaml`. `task ci` and both
CI jobs invoke that definition, and no workflow defines a check inline. That is what `FR-008` is for
and what `SC-004` rests on. The definitions are shared, the tools that run them are not in every case:
the shared job installs the `pre-commit` version its workflow pins (`4.7.0` at `v3.0.0`), while
`requirements-ci.txt` pins `4.5.0`, and `task ci` uses whichever Vale and Goose the workstation has.

**Also not met literally**: `FR-007` and `SC-001` ask that the failing class be named without opening
the log. Two contexts carry the eleven classes, so the check names show only which job failed; each
class is named separately in the run output, which is the log.

**Revisit when**: `FR-008` is reworded to require one shared definition, or `gh-plumbing` offers a
shared workflow that calls a consumer's task entry point.

### Branch-prefix conformance

The five prefixes the governing branching model requires — `feat/`, `fix/`, `docs/`, `chore/`,
`exp/` — are **declared** in `CLAUDE.md` and satisfy `FR-017`, which asks for a declaration.

**Nothing enforces them.** No hook checks a branch name and no required context inspects one, so a
branch named anything at all can open a pull request. `.github/settings.yml` has no field for this,
and a pre-commit hook would guard only the machine that happens to run it.

Recorded because a declared convention with no enforcement reads, from the outside, exactly like an
enforced one. `FR-017` is met; the stronger property nobody promised is not.

**Revisit when**: a shared pull-request linter enters `gh-plumbing`. The rule belongs there — every
consumer needs the same check, and `FR-028` forbids solving it locally.

### External link reachability

The internal link class checks relative paths and intra-document anchors. **External URLs are not
checked.** Their reachability depends on the network, and a gate whose verdict changes with someone
else's outage is not deterministic (`FR-011`).

**Revisit when**: link rot becomes an observed problem rather than a hypothetical one, and can be
checked out-of-band rather than in the gate.

### The review's findings

The gate runs `goose run --explain`, which exercises the host's real parser at no LLM cost. It does
**not** run the full reviews of feature `001`: each consumes a subscription and takes minutes
(`FR-031`).

The gate therefore proves the review recipe still *parses*. It does not prove the review's *findings*
are still correct.

Two further practices sit outside the gate for the same reason, and are named here rather than left
to be inferred from the one above (`FR-031`):

| Practice | Why it cannot be a stage | Who runs it |
|---|---|---|
| Golden-file reconciliation against `tests/goose-implementation-review/expected/` | Needs a full review run to produce a report to reconcile | An operator, before changing the process |
| The self-review that Principle V makes a release condition — the process reviewing its own directory, which must produce no findings | Needs a model. A workflow cannot decide it | An operator, before a release |

**The self-review is a release condition that nothing enforces.** No gate can check it, and the
publish workflow does not read it. It holds because an operator runs it, which is a weaker guarantee
than a check and is recorded as such.

**Revisit when**: a provider makes full runs cheap enough to gate on. All three change status at the
same moment.

### Version-bearing files

The repository declares that it has **none** (`FR-025`). No file in the working tree states a release
version, nothing needs bumping, and no file may be treated as authoritative for one. The tag is the
version.

**Since 2026-12-26 the release workflow reads that declaration.** `.github/release-automation.yml`
carries `version_bearing_files: []`. The shared publish workflow looks there first and infers the files
from the project type only when that file is absent. Until then the declaration was only this
paragraph, which no workflow reads.

**Measured on 2026-12-26: without the file, the publish fails.** Run `51965651097`, a dry run for
`v0.1.1` on `develop` at `5ffb984` with the shared workflow at `v3.0.0`, detected two files and then
stopped in the step `Align version-bearing files (primary path)`:

```text
Detected project type: claude-plugin (2 version-bearing file(s))
KeyError: 'version'
```

The shared workflow found `.claude-plugin/plugin.json`, and from that expected `version` there and
`metadata.version` in `.claude-plugin/marketplace.json`. Neither key exists, on purpose. The plugin
manifest arrived with feature `005` on 2026-11-04 (`7c72960`), after the previous publish run of
2026-08-01, so no earlier run could have shown this. The dry run wrote nothing: it failed before the
step's commit and push, `develop` still pointed at `5ffb984` afterwards, and `v0.1.1` was still a draft.

**What an empty list does**, read from the shared workflow at `v3.0.0` and confirmed by running its
detection script locally against this repository's plugin manifests: the count is `0`, and the three
steps that prepare, align and verify are skipped on that value. No later step needs an entry.

**Measured on 2026-12-26 with the file: the dry run passes.** Run `51970470291`, again for `v0.1.1`, on
`develop` at `3a2846f` with the shared workflow at `v3.0.0`, completed `success`:

```text
Detected project type: override (0 version-bearing file(s))
Release notes pass Vale at error level.
No 'docs/' directory; nothing to audit for freshness.
```

The prepare, align and verify steps were skipped. The freshness step passes because it has nothing to
check, not because it checked something. `v0.1.1` is still a draft, and `develop` did not move.

**Not yet established:**

- Whether a real publish passes at `v3.0.0`. The dry run skips the step that publishes the draft and
  the checks after it, and no real publish has been run at that version.
- Whether the cascade gate passes. A real publish stops unless `release-cd-refresh-master.yml` exists
  and is active. The step is skipped on a dry run, so no dry run can establish it. The API reported
  the workflow as `active` on 2026-12-26.

The propagation to `main` does not read this declaration. It was measured separately on the same day
and fails for another reason: see §"The propagation stops at a missing permission".

**Revisit when**: a file starts to state a release version. It then needs an entry in
`.github/release-automation.yml`; adding only the version leaves the release workflow unaware of it.

### Skill frontmatter validation

**Omitted as a gate class, run as a recorded manual step.** The five skills under `skills/` are checked
against `spec/claude/skill-management/` with claude-shared's `scripts/validate_skills.py`, but that
repository exposes no `.pre-commit-hooks.yaml`, so the script cannot be pinned as a hook the way every
other class here is. Vendoring it would drift; writing a second validator would duplicate a capability
claude-shared owns. The step is therefore run by hand from the pinned release and its result recorded
on the "Validator" line of `skills/README.md` (feature 005, research R8).

**Revisit when**: `nolte/claude-shared` publishes a pre-commit hook for the validator. The request is
tracked as an upstream issue linked from `skills/README.md`.

### Spec citation in the skills

**Omitted on purpose.** claude-shared's skill review requires every skill to cite a `spec/...` path
it implements. The five skills under `skills/` cite none (`recipe-migrate` names
`spec/claude/research-plan-implement/` for its phase discipline only, which is not the specification
it implements): that specification is feature
`005` under `specs/005-recipe-lifecycle-skills/`, and the portability guard forbids any reference
from `skills/` into `specs/`, because a consumer that copies the reusable trees does not have them.
The `spec/claude/` trees the check expects belong to claude-shared and do not resolve in a consumer
either. Citing a path that cannot be read would satisfy the check and help no one. The skill-review
plans under `.audits/skill-review/` keep the finding open rather than downgrade it, which only a
spec change may do.

**Revisit when**: claude-shared's `skill-review` and `spec-driven-development` specs define a spec
anchor for plugins that ship from another repository with a Spec Kit layout. Requested upstream
in https://github.com/nolte/claude-shared/issues/696.

## Portability: measured in a second repository (2026-08-01)

`SC-014` asks that the artifacts work in another repository after changing only declared inputs.
Tested by doing it: a fresh `git init`, a different layout (`docs/`, `config/`, no `process/` tree,
no Goose recipe), and the artifact set copied in unedited.

| Class | Verdict in the foreign repository |
|---|---|
| Format (3 hooks) | pass |
| YAML parse + lint | pass |
| Markdown lint | pass |
| Internal links | pass |
| Prose | pass |
| Recipe schema | **skipped** — no files matched |
| Recipe parse | **skipped** — no files matched |

**No artifact body was edited.** `SC-014` holds.

**The two recipe classes hard-code a path and it does not matter.** Their `entry:` names
`process/goose-implementation-review/recipe.yaml` directly. In a repository without that file the
`files:` pattern matches nothing and the hook *skips* rather than failing — the path degrades into a
no-op instead of an error. Worth recording because reading the config suggests otherwise: a
hard-coded path looks like a portability defect and measurement showed it is not.

**Correction (2026-12-26): the skip is now a failure.** The table and the paragraph above stay as
measured on 2026-08-01, but two things have changed since. A skip exits 0, so the same behaviour let
both recipe classes pass here without checking anything whenever their pattern went stale. Both
hooks now run `scripts/check-every-recipe.sh`, which fails and prints the pattern when no tracked
file matches it. The hooks' `entry:` also names no recipe any more: one pattern in that script
selects every recipe.

Measured again on 2026-12-26 in a fresh repository with `docs/` and `config/` and no recipe, both
recipe classes fail. A consumer without recipes removes the `recipe-schema` and `recipe-parse` hooks
from `.pre-commit-config.yaml` and the matching two `ci:` targets and the `recipe-parse` line of
`ci` from `Taskfile.yml`. A consumer whose recipes live elsewhere changes the pattern in the script.

The other classes added since 2026-08-01 need the same decision, so for the artifact set as it stands
today `SC-014` holds only after such removals. In that repository `check-hooks-apply` named
`recipe-requirement-ids` and `binding-render` as not applying, and `portability` and
`manifest-integrity` failed because the trees they check are absent.

### The one thing that does break

Copying `.vale.ini` without `.vale/config/vocabularies/project/accept.txt` fails with:

```text
E100 [vocab] Runtime error
'project' vocabulary not found; searched: …/.vale/config/vocabularies/project
```

That file is **part of the artifact set**, not incidental repository content — it is the one thing
under `.vale/` that `.gitignore` deliberately keeps tracked while everything else there is synced
from the pinned package. An adopter who copies the config but not the vocabulary gets a runtime error
naming a path rather than a missing file, which is a poor signal for a simple omission.

**Revisit when**: someone adopts these artifacts. The mitigation is documentation, not code — the
error is Vale's and a wrapper that pre-checks the directory would duplicate what the error already
says, less accurately.

## Pre-sync baseline (`FR-014`)

Recorded **before** `.github/settings.yml` was applied, so the settings mechanism's effect is
measurable rather than assumed (quickstart Scenario 4b).

| Setting | Value on 2026-07-31, before first sync | Expected after |
|---|---|---|
| `default_branch` | `main` | `develop` |
| `allow_merge_commit` | `true` | `false` |
| `allow_rebase_merge` | `true` | `false` |
| `allow_squash_merge` | `true` | `true` |
| `delete_branch_on_merge` | `false` | `true` |
| `main` branch protection (classic) | absent | present |
| `main` protection (**ruleset**) | **already active** — see correction below | unchanged |
| `develop` branch | **does not exist** | exists, protected, required checks declared |

### Correction to this baseline (2026-07-31)

The row "`main` branch protection: absent" was **measured wrongly**. It came from
`GET /repos/…/branches/main/protection`, which returns 404 here — but that endpoint reports only
*classic* branch protection. This repository uses a **repository ruleset**, a separate mechanism the
protection endpoint does not see:

| | |
|---|---|
| Ruleset | `default-branch-protection`, enforcement `active` |
| Applies to | `refs/heads/main` |
| Rules | `pull_request`, `deletion`, `non_fast_forward`, `required_linear_history` |

**`SC-008` is therefore already satisfied, and was verified by accident**: an attempt to push six
commits directly to `main` was rejected with "push declined due to repository rule violations". That
is the acceptance criterion demonstrated on live infrastructure rather than by inspection.

**Consequence for the settings work**: `.github/settings.yml` configures *classic* protection, which
coexists with the ruleset rather than replacing it. Both are evaluated and the stricter wins. The
settings file must therefore not be written on the assumption that it is the only thing guarding
`main` — and a future check for "is `main` protected?" must query **both** mechanisms, or it will
report a repository as unprotected while a ruleset is actively rejecting pushes.

**If these values do not change after the file lands, the Settings App is not acting on this
repository** — whatever its installation page shows. The App is demonstrably working in this account
(`gh-plumbing/develop` is protected with a required context), so a failure here would mean the
installation does not cover this repository.

**A caveat worth knowing**: the App reacts to pushes touching *this repository's* settings file. An
upstream change to the portfolio commons propagates to nobody until each consumer touches its own
copy — tracked upstream as `gh-plumbing#331`.

## Gate status at introduction (2026-07-31)

All seven check classes are implemented and **every one has been demonstrated to fail** on a
deliberately introduced defect (`FR-010`, `SC-002`). That is the property that distinguishes a gate
from decoration, and it is verified rather than assumed.

Four classes pass against the existing corpus. Three report findings in material written before the
gate existed:

| Class | Verdict on the corpus | Nature of the findings |
|---|---|---|
| Format | **pass** | — |
| Recipe schema | **pass** | — |
| Recipe parse | **pass** | — |
| Internal links | **pass** | 13 links checked |
| YAML lint | 2 findings | Long lines in generated fixtures |
| Markdown lint | ~214 findings | Line length, bare URLs, inline HTML |
| Prose lint | 43 findings | Vocabulary gaps, not misspellings |

**These are not defects the gate caught; they are the cost of introducing a gate to an existing
corpus.** The distinction matters, because the remedy differs.

**Why the corpus was not simply reformatted.** Part of it lives in published, immutable baseline
revisions. Editing those to satisfy a linter would break the guarantee that a report citing a
revision finds it unchanged — the same rule that forced a revert earlier in this project's history.
Configuration was tuned to the corpus's actual conventions instead, and the residue is recorded here
rather than hidden by loosening rules until nothing reports.

**Consequence for `FR-015`.** The three classes above must **not** be declared as required status
contexts until their findings are resolved. A required check that fails on every pull request from
day one teaches contributors to ignore checks, which costs more than the rule saves.

**Revisit when**: the corpus findings are worked down. The four passing classes can be declared
required immediately; the other three follow.

## Bootstrap: the settings file cannot enable itself (2026-07-31)

The Probot Settings App reacts to pushes on the repository's **default branch**. That branch is
currently `main`, while `.github/settings.yml` lands on `develop` — and the setting the file most
needs to apply is `default_branch: develop`, inherited from the commons.

**The file therefore cannot bring itself into effect.** Nothing is wrong with it; the sequence is
simply circular:

| Step | Blocked by |
|---|---|
| Sync `settings.yml` from `develop` | App watches `main` |
| Make `develop` the default | That is what the sync would do |
| Push `settings.yml` to `main` directly | Ruleset rejects direct pushes |

Three ways out, in descending order of preference:

1. **Switch the default branch to `develop` once, by hand.** A single bootstrap action; every
   subsequent change flows through the file. This is the intended end state anyway.
2. **Merge `develop` into `main` through a pull request.** The ruleset permits this. It also
   contradicts the target model, in which `main` is written only by release propagation.
3. **Wait for the first release to propagate to `main`.** Correct in the long run, but propagation
   is itself blocked (see above), so this does not resolve today.

**Recorded rather than worked around**, because the circularity is a property of the mechanism and
will recur in any repository adopting these settings from a non-default branch. The first option is
a deliberate operator action, not something this feature should perform silently.

**Revisit when**: the default branch is `develop`. At that point the pre-sync baseline above becomes
measurable exactly as quickstart Scenario 4b describes.

## Scenario 4b: measured and passed (2026-07-31)

The default branch was switched to `develop` by hand, breaking the bootstrap circularity recorded
above. Touching `.github/settings.yml` then triggered the sync, which completed within ten seconds.

| Setting | Before | Expected | Measured | |
|---|---|---|---|---|
| `default_branch` | `main` | `develop` | `develop` | ✓ |
| `allow_merge_commit` | `true` | `false` | `false` | ✓ |
| `allow_rebase_merge` | `true` | `false` | `false` | ✓ |
| `allow_squash_merge` | `true` | `true` | `true` | ✓ |
| `delete_branch_on_merge` | `false` | `true` | `true` | ✓ |

26 labels also arrived from the commons. **The Settings App demonstrably acts on this repository** —
established by effect, not by reading an installation page. That distinction was the whole point of
writing the scenario this way.

### A protection block of no-ops is not applied

The first sync did everything above **and left `develop` unprotected**. Both mechanisms agreed:
classic protection returned 404, and the only ruleset covers `refs/heads/main`.

The cause was the block itself. `contexts: []` together with `required_approving_review_count: 0`
amounts to requiring nothing, and GitHub does not create a protection consisting entirely of no-ops.

The empty `contexts` list was correct and **stays**: a required context that no workflow produces
blocks every pull request forever. What was added are rules that bite without inventing a phantom
check — `required_linear_history`, `allow_force_pushes: false`, `allow_deletions: false`. Measured
after the second sync: all three active.

**The trap generalises.** A settings file can report success, apply most of itself, and silently skip
a branch entry that reduces to nothing. Verifying "the sync ran" is not the same as verifying "the
protection exists" — only the second question was worth asking, and asking the first would have
produced a confident, wrong answer.

Review and status-check requirements follow in `T027`, once the workflow that emits those checks
exists.

### Protection state after both syncs

| Branch | Mechanism | Rules |
|---|---|---|
| `main` | Repository ruleset `default-branch-protection` | `pull_request`, `deletion`, `non_fast_forward`, `required_linear_history` |
| `develop` | Classic protection, from `.github/settings.yml` | `required_linear_history`, no force pushes, no deletions |

Two branches, two different mechanisms, deliberately. A check for "is this branch protected?" must
query both, or it will report `main` as unprotected while a ruleset actively rejects pushes to it.

### Protection is restored, not merely created (`SC-007`, 2026-08-01)

**A file that creates protection once and a file that restores it are indistinguishable until the
rule is deleted.** Every measurement before this one confirmed only the first property, because
protection had never been absent after the file existed.

So it was deleted on purpose. `DELETE /repos/…/branches/develop/protection` succeeded and the
endpoint then returned `Branch not protected` (404) — `develop` was genuinely unguarded, not
apparently so. Touching `.github/settings.yml` through PR #4 brought it back **within 20 seconds of
the merge**, with every captured field identical to the pre-deletion baseline:

| Field | Before | After |
|---|---|---|
| `required_status_checks.contexts` | `shared / Static CI Tests`, `Tooled Checks` | same |
| `strict` | `true` | `true` |
| `required_linear_history` | `true` | `true` |
| `allow_force_pushes` | `false` | `false` |
| `allow_deletions` | `false` | `false` |
| `enforce_admins` | `false` | `false` |
| `required_pull_request_reviews` | `null` | `null` |

Seven of seven identical. `SC-007` holds.

**The window was deliberate and bounded.** `develop` was unprotected for one merge. That is the only
way to observe the property, and the alternative — asserting restoration because the file looks
right — is the failure mode this repository has already recorded twice.

**Revisit when**: the `develop` entry changes shape. A restored protection proves this file governs
the branch; it does not prove any future edit to it will be applied.

## Gate in CI: status after the first four runs (2026-07-31)

The gate now runs on every push and pull request to `develop`, in two jobs.

| Class | CI verdict | Note |
|---|---|---|
| Format (3 hooks) | **pass** | |
| YAML parse + lint | **pass** | |
| Recipe schema | **pass** | |
| Internal links | **pass** | |
| **Recipe parse** | **pass** | goose installs on the runner and validates against the host's own parser |
| Markdown lint | fail | The documented corpus backlog: 172 line-length, 12 inline HTML, 10 bare URLs |
| Prose lint | fail | Environment defect, see below |

**Five of seven classes pass in CI.** The recipe parse class passing matters most: it proves the
host's real parser runs on a runner at no LLM cost, which is the strongest check in the set.

### Four runs, three defects, all mine

Each failure was in the pipeline rather than in the code it checks, and each was found by running it:

1. **`errata-ai/vale-action` cannot be used to place a binary.** It lints as its primary function and
   exited 2 before the style package was synced; `fail_on_error: false` did not prevent it. Vale is
   now installed by downloading the pinned release. That download ran unverified until issue #18:
   it now goes through `nolte/gh-plumbing/actions/setup-vale`, which checks the asset against the
   SHA-256 committed in `.vale-version` before unpacking it. The Goose installer in the same job
   stayed unverified until 2026-12-24, and reading its log then showed a second defect: fetched from
   the `v1.45.0` tag, `download_cli.sh` still printed `Downloading stable release` and installed the
   moving `stable` asset, because it only honours a version passed as `GOOSE_VERSION`. The recipe
   parse class had therefore been running whatever `stable` pointed at, not the documented 1.45.0; the
   log names no version, and the two assets' digests differ. The job now runs
   `scripts/setup-goose.sh`, which downloads the asset named in `.goose-version` from the version's
   own tag and checks it against the committed SHA-256 before unpacking.
2. **A pre-commit hook with no `stages:` key runs in every stage.** `--hook-stage manual` therefore
   re-ran the six classes the shared job already covered and failed the tooled job for their
   findings. The two tool-dependent hooks are now named explicitly.
3. **Linting immutable revisions.** The shared job failed on `MD034` inside
   `baselines/goose/2026-07-31/`, a published revision that must not be edited. `baselines/goose/` is
   now excluded for the same reason `.specify/` and `.claude/` are: what must not be changed must not
   be linted.

### Resolved: the vale vocabulary path

**Cause: committed sync artefacts, not a path bug.** An earlier sync had been committed before
`.gitignore` covered it. Those copies sat under `.vale/.vale-config/styles/`, a path the current
config does not search, while `.vale-config/0-nolte-styles.ini` re-declared `StylesPath` relatively.
Vale searched the right place, found nothing, and a stale copy sat nearby doing nothing.

Only this project's own vocabulary is tracked now. A clean-checkout simulation confirmed sync
populates the path the config searches.

Twelve terms were then flagged, and each was read before acceptance —
`automations`, `headlessly`, `parsable`, `unconstructible` and similar. **None was a misspelling.**

`Vale.Terms` is disabled for the same structural reason as several markdown rules: it enforces
vocabulary casing and flags `# Ruleset — Revision 2026-07-31`, a heading inside a published,
immutable revision. Spelling is enforced; casing is not.

### Superseded: the original vocabulary-path entry

`vale sync` writes the package to `<StylesPath>/.vale-config/styles`, while `Vocab = technical`
searches `<StylesPath>/config/vocabularies`. The two disagree, so the vocabulary is never found in a
clean checkout.

**It passes locally only because an earlier sync left the directory behind**, and that directory is
gitignored — so the local pass proves nothing about a fresh environment. This is precisely the class
of defect a cold CI run exists to expose, and it stayed hidden until the sync output stopped being
discarded.

**Revisit**: set `Vocab` to the path the package actually populates, or point `StylesPath` at it.
Requires one more measurement against a clean checkout, not a guess.

### Both contexts are now required

`shared / Static CI Tests` and `Tooled Checks` are declared as required status contexts on `develop`
and confirmed applied. **Both were verified green in CI before being required** — a context that no
workflow produces blocks every pull request forever, and one that always fails teaches contributors
to ignore checks.

**All ten hooks pass, in both stages, locally and in CI.**

## Release chain: built, partly verified (2026-07-31)

Five workflows are in place, each a thin wrapper around a pinned shared workflow.

| Piece | Status |
|---|---|
| Release drafter | **verified** — ran on push to `develop` and produced draft `v0.1.0` |
| Draft notes | Empty ("No changes"), correctly: nothing has been merged via pull request yet |
| Publish, refusal on unknown tag | **verified** — dispatch for `v99.99.99` failed as required |
| Publish, dry run on a valid draft | **fails, cause not yet established** |
| Propagation | Expected not to start under the default token; escape hatch present |

### The unresolved publish failure

A dry run against the real draft `v0.1.0` fails with **zero jobs started**, so no log exists to read.
The release correctly remains a draft, so nothing was published in error.

Ruled out by measurement:

- All six `reusable-*` workflows exist at the pinned tag `v1.1.26`.
- The secrets contract matches: `token` required, `app-private-key` optional.
- `auto-align` **is** a valid input — see the correction below.

**A wrong diagnosis is recorded here on purpose.** I concluded `auto-align` was not an input because
a `grep` over the workflow returned nothing, removed it, and pushed the "fix". Reading the contract
properly — parsing the YAML instead of grepping it — shows the inputs are
`tag, dry_run, app-id, asset-filename, auto-align`. The empty output was a failure of my command,
not evidence of absence, and I treated it as evidence. The input has been restored.

**Superseded (2026-08-01)**: the guess in this paragraph was also wrong. It named the caller's syntax
or a permissions condition as the remaining candidates; the cause was a duplicated concurrency group.
The first half of the sentence was right and load-bearing — the failure *is* at workflow level rather
than inside a job — which is exactly why a concurrency deadlock fits and a permissions error does
not. See "The publish dry run: resolved".

## Correction: the portfolio App identity does exist (2026-07-31)

Two entries above rest on a premise that is **wrong**. The spec's Assumptions state "No portfolio App
identity is available initially", and this file repeated it as the reason release propagation cannot
cascade.

Measured instead:

| | |
|---|---|
| `PORTFOLIO_APP_ID` | present, as a repository variable |
| `PORTFOLIO_APP_PRIVATE_KEY` | present, as a repository secret |

I discovered this while testing the opposite hypothesis — that the publish workflow failed *because*
the secret was missing. It was not, and the credentials had been there the whole time. The
assumption was inherited from the spec and never checked, which is the failure this project's
evidence rules exist to prevent.

**What follows**: the propagation entry needs re-testing rather than rewriting from another
assumption. With an App identity available, the `release: published` cascade may well fire, and the
"expected not to complete" note may be obsolete. That is a measurement to take, not a conclusion to
draw here.

## The publish dry run: resolved (2026-08-01)

**Cause: this caller declared the same concurrency group as the workflow it calls.**

`reusable-release-publish.yml` sets `concurrency: group: release-publish` itself. Concurrency groups
are scoped to the repository, not to a single workflow, so a caller that declares the same group
holds it while the job it spawns queues for it. The run cannot make progress and is terminated before
any job exists.

That explains every symptom exactly: zero jobs, no annotation, no log, and a `failure` conclusion
reached in seconds. The fix is one deletion — `.github/workflows/release-publish.yml` no longer
declares concurrency, and carries a comment saying why it must not.

`FR-027` (a publish is never cancelled in flight) still holds. It is satisfied by the called
workflow, which sets `cancel-in-progress: false`, not by the caller.

**Verified after the fix**: dispatch of `v0.1.0` with `dry_run: true` completed `success` with one
job. The log shows `Draft 'v0.1.0' resolved at 786af6c (reachable from origin/develop)`, and the
release remained `isDraft: true`.

**How it was found.** Not by reasoning about my own file — six measurements against it had already
come back clean. By diffing against `claude-home-assistant`, the portfolio repository whose last
publish run succeeded. Its caller has no concurrency block. The general lesson is in the table below:
every one of my hypotheses was about something being *absent* (a missing secret, a missing input, a
missing workflow), while the defect was something *present* that should not have been. A comparison
against a working instance finds that class of defect; inspecting the broken one does not.

### What was ruled out first

Four dispatches, all failing with **zero jobs started and no annotation**. The release correctly
stays a draft each time, so nothing has been published in error.

Ruled out by measurement:

| Hypothesis | Result |
|---|---|
| The reusable workflow is missing at the pinned tag | All six exist at `v1.1.26` |
| The input signature differs between `v1.1.26` and `develop` | Identical: `tag, dry_run, app-id, asset-filename, auto-align` |
| `auto-align` is not a valid input | It **is** valid — I removed it wrongly and restored it |
| Cross-repository calls are blocked | `reusable-pre-commit` succeeds cross-repository in the same run set |
| The App secret is missing | It exists |
| The caller differs structurally from the working original | Identical apart from the ref |

Every entry above is a correct measurement and a useless one: each confirmed that a thing which
*could* have been missing was in fact present. Three of the hypotheses were wrong outright, and two
of them led me to change working files, which had to be reverted. The cost of that approach is
recorded here so the next comparable failure starts with a diff against something that works.
