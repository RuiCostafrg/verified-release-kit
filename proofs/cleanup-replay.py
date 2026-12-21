"""Replay the Lean decisions against the verifier's EXIT trap in a disposable tree."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

here = Path(__file__).resolve().parent
source = (here.parent / "scripts/verify-homebrew-formula.sh").read_text()
trap = source[source.index("cleanup() {"):source.index("trap cleanup EXIT") + len("trap cleanup EXIT")]
script = """set -euo pipefail
WORK=$1
keep_work=$2
decided=0
OUTPUT_FILE=/dev/null
""" + trap + '\nexit "$3"\n'

model = subprocess.run(
    ["lake", "env", "lean", "--run", "ReplayCleanup.lean"],
    cwd=here, check=True, stdout=subprocess.PIPE, text=True,
)
cases = model.stdout.splitlines()
if len(cases) != 12:
    raise ValueError(f"expected 12 cleanup cases, got {len(cases)}")
with TemporaryDirectory() as root:
    for index, case in enumerate(cases):
        owned, failed, keep, delete = case.split()
        path = Path(root) / str(index)
        path.mkdir()
        sentinel = path / "sentinel"
        sentinel.write_text("caller data")
        result = subprocess.run(
            ["bash", "-c", script, "replay", str(path) if owned == "1" else "", keep, failed],
            cwd=root, check=False,
        )
        if result.returncode != int(failed) or path.exists() == (delete == "1"):
            raise AssertionError(f"cleanup disagrees with Lean for {case}")
        if delete == "0" and sentinel.read_text() != "caller data":
            raise AssertionError(f"cleanup changed retained data for {case}")
print(f"{len(cases)} EXIT trap cases agree with Lean")
