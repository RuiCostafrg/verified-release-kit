#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../proofs"
pdd-kit tool lean install
if grep -nE '\b(sorry|admit|native_decide|axiom)\b' ./*.lean; then
  echo 'Unexpected proof bypass or axiom in the model' >&2
  exit 1
fi
lake --wfail build
python3 -I cleanup-replay.py
python3 -I semver-test.py
python3 -I stage-replay.py
bash ../tests/verify-homebrew-formula.test.sh verify_dir
