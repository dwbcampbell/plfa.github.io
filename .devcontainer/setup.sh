#!/usr/bin/env bash
# One-time setup for a PLFA codespace: Agda 2.7.0.1 (the version PLFA's CI uses),
# the Agda standard library (a PLFA submodule), and Agda's library config.
set -euo pipefail

AGDA_VERSION=2.7.0.1
WS="$(pwd)"                              # the repository root
AGDA_DIR="${AGDA_DIR:-$HOME/.agda}"
VENV="$HOME/.local/agda-venv"

echo "==> Fetching the Agda standard library (PLFA submodule)"
git submodule update --init --depth 1

echo "==> Installing Agda $AGDA_VERSION from PyPI"
python3 -m venv "$VENV"
"$VENV/bin/pip" install --quiet "agda==$AGDA_VERSION"
mkdir -p "$HOME/.local/bin"
ln -sf "$VENV/bin/agda" "$HOME/.local/bin/agda"

# The PyPI package omits Agda's built-in modules (Agda.Primitive etc.),
# so copy them from the matching Agda source release.
DATA_DIR="$("$VENV/bin/agda" --print-agda-data-dir)"
if [ ! -d "$DATA_DIR/lib/prim" ]; then
  echo "==> Adding Agda's primitive library files"
  TMP="$(mktemp -d)"
  git clone --quiet --depth 1 --branch "v$AGDA_VERSION" \
      --filter=blob:none --sparse https://github.com/agda/agda "$TMP/agda"
  git -C "$TMP/agda" sparse-checkout set src/data/lib
  mkdir -p "$DATA_DIR"
  cp -r "$TMP/agda/src/data/lib" "$DATA_DIR/"
  rm -rf "$TMP"
fi

echo "==> Registering the standard library and PLFA with Agda"
mkdir -p "$AGDA_DIR"
printf '%s\n' "$WS/standard-library/standard-library.agda-lib" \
              "$WS/src/plfa.agda-lib" > "$AGDA_DIR/libraries"
printf '%s\n' standard-library plfa > "$AGDA_DIR/defaults"

echo "==> Checking a PLFA chapter (the first run compiles part of the standard library)"
(cd "$WS/src" && "$VENV/bin/agda" plfa/part1/Naturals.lagda.md > /dev/null)

"$VENV/bin/agda" --version | head -1
echo "==> Done."
