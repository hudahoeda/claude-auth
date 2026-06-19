#!/usr/bin/env bash
# Symlink claude-auth into ~/.local/bin (or $PREFIX/bin).
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/bin/claude-auth"
BIN="${PREFIX:-$HOME/.local}/bin"
mkdir -p "$BIN"
ln -sfn "$SRC" "$BIN/claude-auth"
chmod +x "$SRC"
echo "linked $BIN/claude-auth -> $SRC"

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "warning: $BIN is not on your PATH — add it to use 'claude-auth'." ;;
esac
