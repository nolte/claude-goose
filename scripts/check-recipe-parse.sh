#!/usr/bin/env bash
# Recipe parse class (FR-006).
#
# Delegates to the host's own parser via `goose run --explain`, which loads and
# validates a recipe without any model call. It exercises the real implementation
# rather than a schema this project wrote, and it costs nothing.
#
# Feature 001 measured that five of its ten baseline criteria are enforced by
# exactly this parser.
set -euo pipefail

recipe="${1:?usage: check-recipe-parse.sh <recipe.yaml>}"

if ! command -v goose >/dev/null 2>&1; then
  echo "goose not installed — recipe parse class cannot run" >&2
  echo "This is a hard failure, not a skip: a class that silently passes when" >&2
  echo "its tool is missing reports coverage that does not exist (FR-010)." >&2
  exit 1
fi

# The exit code decides as well as the output: a goose that crashes prints no
# `Error:` line, and judging by that line alone would report the recipe as ok.
rc=0
out="$(goose run --recipe "$recipe" --explain 2>&1)" || rc=$?
if [ "$rc" -ne 0 ] || grep -q '^Error:' <<<"$out"; then
  echo "recipe parse: REJECTED by the host ($recipe, goose exit $rc)" >&2
  # All of it, not only the `Error:` lines: a crash has none, and a rejection
  # without its reason cannot be acted on.
  printf '%s\n' "$out" | sed 's/^/  /' >&2
  exit 1
fi

echo "recipe parse: ok ($recipe)"
