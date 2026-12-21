#!/usr/bin/env bash
# Linux x64 CI only. Cache the installed tools under a hash of this script.
set -euo pipefail
tools="$HOME/.cache/pdd-tools"
lean="$tools/elan/toolchains/leanprover--lean4---v4.37.0"
echo "ELAN_HOME=$tools/elan" >> "$GITHUB_ENV"
printf '%s\n' "$tools/node/bin" "$lean/bin" >> "$GITHUB_PATH"
if [[ "${CACHE_HIT:-}" == true ]]; then
  exit 0
fi

fetch() {
  local archive="$RUNNER_TEMP/${1##*/}"
  curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL "$1" -o "$archive"
  echo "$2  $archive" | sha256sum --check
  mkdir -p "$3"
  tar -xf "$archive" --strip-components=1 -C "$3" "${@:4}"
}

# Only Init and Std are imported. Keep the shared runtime and Lake, omit
# compiler sources and static libraries used to link native executables.
fetch https://github.com/leanprover/lean4/releases/download/v4.37.0/lean-4.37.0-linux.tar.zst \
  7b808df6098591a7f3ce1d473e7a6d55043683fc9fb35242db744ce871f25a43 "$lean" \
  --wildcards '*/bin/lean' '*/bin/lake' '*/lib/*.so*' '*/lib/lean/Init*' '*/lib/lean/Std*' '*/share/lean' &
lean_pid=$!
fetch https://nodejs.org/dist/v24.20.0/node-v24.20.0-linux-x64.tar.xz \
  2f2c0da162318f0de47665410c7c8c2ed3d36c8f3105de4bbc61176c70a7cbf2 "$tools/node"
fetch https://github.com/githubnext/pdd-kit/releases/download/0.0.14/pdd-kit-0.0.14-linux-x64.tar.gz \
  6d462302a821f026a0dcdb345d1c297eace6e797ae51c11e7634cc31f365e0ce "$tools/kit"
export PATH="$tools/node/bin:$PATH"
(cd "$tools/kit" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund)
ln -s ../../kit/bin/pdd-kit.mjs "$tools/node/bin/pdd-kit"
chmod +x "$tools/node/bin/pdd-kit"
wait "$lean_pid"
