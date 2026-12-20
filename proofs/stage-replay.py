"""Run the unchanged Bash stage loop and posting functions with offline shims."""
from itertools import product
from pathlib import Path
import subprocess

source = (Path(__file__).resolve().parents[1] / "scripts/local-ci.sh").read_text()
posting = source[source.index("_post_success()"):source.index("# ── integrity checks")]
loop = source[source.index('for s in "${SELECTED[@]}"; do',
                           source.index("# ── runner")):]
shim = r'''
set -euo pipefail
NO_SIGNOFF=$1; left=$2; right=$3; fail_post=$4
SELECTED=(first second); head_sha=base; signoff_failed=0
stage_first() { [ "${left:2:1}" = 1 ]; }
stage_second() { [ "${right:2:1}" = 1 ]; }
_worktree_status() { [ "${bits:${phase}:1}" = 1 ] || echo dirty; }
git() { if [ "${bits:$((phase-1)):1}" = 1 ]; then echo base; else echo other; fi; }
gh() {
  printf '%s %s\n' "$2" "$5" >> "$log"
  [ "$2" != create ] || [ "$fail_post" = 0 ]
}
_log() { :; }; _ok() { :; }; _warn() { :; }; _fail() { exit 1; }
'''
# Use local DEBUG instrumentation only at the two observation boundaries.
# It runs in the parent shell before each assignment; source loop is unchanged.
instrumentation = r'''
observe() {
  case "$1" in
    stage_status=*) phase=1; if [ "$s" = first ]; then bits=$left; else bits=$right; fi;;
    post_status=*) phase=4;;
  esac
}
log=$5
: > "$log"
trap 'observe "$BASH_COMMAND"' DEBUG
'''
from tempfile import TemporaryDirectory
with TemporaryDirectory() as tmp:
    path = Path(tmp) / "trace"
    cases = 0
    inputs = ["".join(bits) for bits in product("01", repeat=5)]
    for offline, left, right in product((False, True), inputs, inputs):
        for fail_post in ((False, True) if left == right == "11111" else (False,)):
            trace = []
            rc = 0
            for name, bits in (("first", left), ("second", right)):
                pre_head, pre_clean, command, post_head, post_clean = map(int, bits)
                if not (pre_head and (offline or pre_clean)):
                    rc = 1
                    break
                if not (command and post_head and (offline or post_clean)):
                    if not offline:
                        trace.append("fail " + name)
                    rc = 1
                    break
                if not offline:
                    trace.append("create " + name)
            rc = rc or (fail_post and not offline)
            result = subprocess.run(
                ["bash", "-c", shim + posting + instrumentation + loop,
                 "replay", str(int(offline)), left, right, str(int(fail_post)),
                 str(path)], capture_output=True, text=True, check=False,
            )
            assert result.returncode == rc and path.read_text().splitlines() == trace, (
                offline, left, right, fail_post, result.returncode, result.stderr,
                path.read_text(), rc, trace,
            )
            cases += 1
print(f"{cases} source-loop traces match the independent stage rules")
