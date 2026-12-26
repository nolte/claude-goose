#!/usr/bin/env bash
# Runs a one-recipe check over every Goose recipe tracked in the repository.
#
# Fails when there is none. Left to a hook's `files:` key, an empty selection is
# a skip with exit 0: a renamed recipe or a stale pattern would switch the class
# off while the gate stayed green.
#
# The selection reads the tracked tree, not the file names pre-commit passes.
# Those hold only what a commit touches, so an empty list there is the normal
# case and says nothing about whether the repository has recipes.
set -euo pipefail

check="${1:?usage: check-every-recipe.sh <check-script>}"

# The one definition of which files are recipes: the process's own and any the
# lifecycle plugin produces under recipes/. Test fixtures are left out because
# some of them are broken on purpose.
pattern='^(process/goose-implementation-review/(bindings/goose/)?recipe|recipes/[^/]+/recipe)\.yaml$'

# NUL-separated, because git quotes unusual names otherwise and a quoted name
# would drop out of the selection unnoticed.
mapfile -d '' -t recipes < <(git ls-files -z | grep -zE -- "$pattern")

if [ "${#recipes[@]}" -eq 0 ]; then
  echo "no tracked file matches the recipe pattern, so nothing was checked:" >&2
  echo "  $pattern" >&2
  echo "This is a hard failure, not a skip. If the recipes moved, correct the" >&2
  echo "pattern in scripts/check-every-recipe.sh; if this repository has none," >&2
  echo "remove the recipe hooks from .pre-commit-config.yaml." >&2
  exit 1
fi

fail=0
for recipe in "${recipes[@]}"; do
  "$check" "$recipe" || fail=1
done
exit "$fail"
