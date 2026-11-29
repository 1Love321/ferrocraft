#!/usr/bin/env bash
# Runs the release engine against the local test server on 127.0.0.1:25565 (local use only).
# Downloads the vanilla 1.8.9 client jar from Mojang once, and checks its SHA-1.
# Env: FC_ENGINE (engine binary), FC_GAME_DIR (default: $TMPDIR/ferrocraft-game), FC_USERNAME (default: Player),
# FC_PORT (default: 25565). Extra arguments go to the engine (for example --width 1280 --height 720).
set -euo pipefail

URL="https://launcher.mojang.com/v1/objects/3870888a6c3d349d3771a3e9d16c9bf5e076b908/client.jar"
SHA1="3870888a6c3d349d3771a3e9d16c9bf5e076b908"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ENGINE="${FC_ENGINE:-${CARGO_TARGET_DIR:-$ROOT/target}/release/ferrocraft-engine}"
GAME="${FC_GAME_DIR:-${TMPDIR:-/tmp}/ferrocraft-game}"
JAR="$GAME/versions/1.8.9/1.8.9.jar"

sha1_of() { if command -v sha1sum >/dev/null; then sha1sum "$1" | cut -d' ' -f1; else shasum -a 1 "$1" | cut -d' ' -f1; fi; }

[ -x "$ENGINE" ] || { echo "engine not found: $ENGINE (build it with: cargo build --release -p ferrocraft-engine)" >&2; exit 1; }
if [ ! -f "$JAR" ] || [ "$(sha1_of "$JAR")" != "$SHA1" ]; then
  mkdir -p "$(dirname "$JAR")"
  curl -fsSL -o "$JAR" "$URL"
  [ "$(sha1_of "$JAR")" = "$SHA1" ] || { echo "client jar sha1 mismatch" >&2; rm -f "$JAR"; exit 1; }
fi

exec "$ENGINE" --username "${FC_USERNAME:-Player}" --version 1.8.9 --gameDir "$GAME" \
  --server 127.0.0.1 --port "${FC_PORT:-25565}" "$@"
