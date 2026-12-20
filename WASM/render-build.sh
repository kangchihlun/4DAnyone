#!/usr/bin/env bash
# Assemble the static site Render publishes: the player at the root and the
# official example model beside it. web/player_core.wasm is committed, so the
# build needs no Rust toolchain.
set -euo pipefail
cd "$(dirname "$0")"

MODEL_URL="${MODEL_URL:-https://huggingface.co/AntResearch/4DAnyone/resolve/main/data/4dgs/examples/chris.npz}"

rm -rf dist
mkdir -p dist/models
cp -r web/. dist/
curl --fail --location --silent --show-error --retry 3 -o dist/models/chris.npz "$MODEL_URL"

# A truncated or HTML error download would only fail later, in the browser.
size=$(wc -c < dist/models/chris.npz)
if [ "$size" -lt 1000000 ] || [ "$(head -c 2 dist/models/chris.npz)" != "PK" ]; then
  echo "Model download looks wrong (${size} bytes)" >&2
  exit 1
fi
echo "dist/ ready: $(find dist -type f | wc -l) files, model ${size} bytes"
