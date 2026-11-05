# Pre-analysis — nolte/claude-goose#16 (group member)

**Issue**: https://github.com/nolte/claude-goose/issues/16, author nolte (trusted)
**Group**: 2026-11-05-lifecycle-version-migration. `authorised_by: 2026-11-05-lifecycle-version-migration/plan-approval` (resolved: the group artifact exists, carries the approval and lists #16)
**Classification**: feature-request, recorded from the authorisation, not asked
**Requirements gate**: the operator override covered by the group plan; acceptance is stated in the issue
**Asserted cause, verified**: "no skill performs the migration". `grep -rln -i migrat skills/*/SKILL.md` lists only recipe-plan and recipe-implement, and both only *refuse* and say "needs migrating" (`skills/recipe-plan/SKILL.md:61-62`). Established.

## Work packages (inside the group matrix row for #16)

| Id | Package | Specialist | Check |
|---|---|---|---|
| 16-1 | `skills/recipe-migrate/SKILL.md` + `references/transforms.md` (0.1.0→0.2.0, 0.2.0→0.3.0), VERSION.md entry, skills/README.md delimitation row | nolte-claude-dev:claude-plugin-developer | validate_skills.py, no Critical |
| 16-2 | `contracts/skill-interfaces.md` section, README.md / CLAUDE.md five skills | generalist (no matching specialist) | grep |
| 16-3 | Fixture run: no-op on 0.3.0; 0.2.0 fixture reproduces 49b02ca | generalist, following the skill's procedure | diff |
