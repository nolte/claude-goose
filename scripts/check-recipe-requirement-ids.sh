#!/usr/bin/env bash
# Recipe requirement id class.
#
# Lifecycle 0.3.0 renamed recipe requirements from `R-<n>` to `RR-<n>`, because
# `R-` followed by a number is the shape baseline criteria have (`R-001`), and
# two id schemes sharing one prefix cannot be told apart in a traceability
# table. Nothing mechanical kept the old shape from coming back; this does.
#
# The check enumerates the CLASS, not the sites the rename touched: any id that
# is the letter R alone, a hyphen, and then
#   - a number of one or two digits with no leading zero (R-1, R-12), or
#   - a placeholder: a bare letter, {{n}}, or <n>     (R-n, R-{{n}}, R-<n>).
# Baseline criteria are three digits, zero-padded (R-001, R-010) and therefore
# never match; neither does any id with a longer prefix (RR-1, FR-1).
#
# Which files are checked is declared on the hook in .pre-commit-config.yaml
# (`files:`), not here, so the scope has one definition.
#
# A LEGITIMATE occurrence opts out in one of two ways, both explicit:
#   1. One line: put the marker `recipe-requirement-ids: allow` on that line,
#      e.g. in an HTML comment. Use it for prose that has to name the old
#      scheme. The marker exempts its own line and nothing else.
#   2. One whole file that must stay byte-faithful to the old scheme, such as a
#      migration fixture: add its exact path to the hook's `exclude:`. A
#      directory there would hide real regressions; name files.
set -euo pipefail

marker='recipe-requirement-ids: allow'
pattern='(^|[^A-Za-z0-9])R-(([1-9][0-9]?|[a-z])([^A-Za-z0-9]|$)|\{\{[a-z]+\}\}|<[a-z]+>)'

[ "$#" -gt 0 ] || { echo "usage: check-recipe-requirement-ids.sh <file>..." >&2; exit 2; }

fail=0
for f in "$@"; do
  [ -f "$f" ] || { echo "recipe-requirement-ids: not a file: $f" >&2; exit 2; }
  if hits=$(grep -IHnE -- "$pattern" "$f" | grep -vF -- "$marker"); then
    echo "$hits" | sed 's/^/  FAIL  /' >&2
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  {
    echo
    echo "recipe-requirement-ids: old-scheme recipe requirement id found."
    echo "  Recipe requirements are RR-<n>; R-<n> is the shape of a baseline criterion."
    echo "  A legitimate mention carries the marker '$marker' on its line."
  } >&2
  exit 1
fi
