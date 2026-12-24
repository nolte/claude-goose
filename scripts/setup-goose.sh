#!/usr/bin/env bash
#
# setup-goose.sh — install the pinned Goose CLI, checksum-verified.
#
# Reads the version and the SHA-256 of its Linux x86_64 release asset from
# `.goose-version`, downloads exactly that asset from the version's own release
# tag, and refuses to unpack it when the digest differs.
#
# Why not the upstream installer: `download_cli.sh` installs the moving `stable`
# release unless GOOSE_VERSION is set, whatever tag the installer itself was
# fetched from, and verifies nothing. The recipe parse class is only evidence
# about the documented host version if that version is the one that ran.
#
#   setup-goose.sh            install into ${GOOSE_BIN_DIR:-$HOME/.local/bin}
#
# Exit codes:
#   0  installed, and `goose --version` reports the pinned version
#   1  download failed, digest mismatch, or the binary reports another version
#   2  unsupported platform, or `.goose-version` missing or malformed

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PIN="$ROOT/.goose-version"
BIN_DIR="${GOOSE_BIN_DIR:-$HOME/.local/bin}"

die() {
  printf 'setup-goose: %s\n' "$1" >&2
  exit "${2:-1}"
}

[ -r "$PIN" ] || die "missing or unreadable: $PIN" 2

version=$(sed -n 's/^GOOSE_VERSION=//p' "$PIN")
pinned=$(sed -n 's/^GOOSE_SHA256=//p' "$PIN")
sha=${pinned%% *}
asset=${pinned##* }

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "GOOSE_VERSION is not X.Y.Z in $PIN" 2
[[ "$sha" =~ ^[0-9a-f]{64}$ ]] || die "GOOSE_SHA256 is not a SHA-256 digest in $PIN" 2
[[ "$asset" =~ ^goose-[A-Za-z0-9_.-]+\.tar\.bz2$ ]] || die "GOOSE_SHA256 names no .tar.bz2 asset in $PIN" 2

# The pin names one asset. Installing it on a platform it was not built for
# would fail later and less clearly.
[ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || die "only Linux x86_64 is pinned; this is $(uname -s) $(uname -m)" 2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

url="https://github.com/aaif-goose/goose/releases/download/v$version/$asset"
curl -fsSL --retry 3 -o "$work/$asset" "$url" || die "could not download $url"

printf '%s  %s\n' "$sha" "$asset" >"$work/SHA256SUMS"
(cd "$work" && sha256sum --check --strict --quiet SHA256SUMS) ||
  die "digest mismatch for $asset; expected $sha. Nothing was unpacked."

mkdir "$work/unpacked"
tar -xjf "$work/$asset" -C "$work/unpacked" || die "could not unpack $asset"
[ -f "$work/unpacked/goose" ] || die "the archive holds no goose binary"

mkdir -p "$BIN_DIR"
install -m 0755 "$work/unpacked/goose" "$BIN_DIR/goose"

reported=$("$BIN_DIR/goose" --version) || die "the installed binary does not run"
case "$reported" in
*"$version"*) ;;
*) die "installed binary reports '$reported', not $version" ;;
esac

printf 'Installed goose %s into %s (SHA-256 verified)\n' "$version" "$BIN_DIR"
