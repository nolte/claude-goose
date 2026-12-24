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
#   - a one-letter placeholder, bare, in braces or in angle brackets
#     (R-n, R-{{n}}, R-{{ n }}, R-<n>).
# Baseline criteria are three digits, zero-padded (R-001, R-010), with
# placeholders of more than one letter (R-<nnn>), and therefore never match;
# neither does any id with a longer prefix (RR-1, FR-1). The price of that
# separation: R-0, R-01 and three-digit numbers are not judged, because nothing
# distinguishes them from a baseline criterion.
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

# Bytes, not characters: the verdict must not depend on the locale of the
# machine, or a workstation and a runner could disagree (SC-004).
export LC_ALL=C

marker='recipe-requirement-ids: allow'
pattern='(^|[^A-Za-z0-9])R-([1-9][0-9]?([^0-9]|$)|[A-Za-z]([^A-Za-z0-9]|$)|\{\{ *[A-Za-z] *\}\}|<[A-Za-z]>)'

[ "$#" -gt 0 ] || { echo "usage: check-recipe-requirement-ids.sh <file>..." >&2; exit 2; }

fail=0
for f in "$@"; do
  [ -f "$f" ] || { echo "recipe-requirement-ids: not a file: $f" >&2; exit 2; }
  # grep: 0 = hits, 1 = clean, anything else = it could not read the file. The
  # last must not pass as "clean". `-a` so a stray NUL byte hides nothing.
  rc=0
  hits=$(grep -anE -- "$pattern" "$f") || rc=$?
  [ "$rc" -le 1 ] || { echo "recipe-requirement-ids: cannot read: $f" >&2; exit 2; }
  # The marker is looked for in the line only -- the path is added afterwards.
  hits=$(printf '%s\n' "$hits" | grep -vF -- "$marker" | grep . || true)
  if [ -n "$hits" ]; then
    # The path is printed, never spliced into a sed program: a file name is
    # input, and sed would run what it found in one.
    while IFS= read -r hit; do
      printf '  FAIL  %s:%s\n' "$f" "$hit" >&2
    done <<EOF
$hits
EOF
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
