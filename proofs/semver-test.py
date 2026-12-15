"""Differential replay of Bash semver_gt on syntactically valid release cores."""
import itertools
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
src = (root / "scripts/verify-homebrew-formula.sh").read_text()
start = src.index("semver_gt()")
end = src.index("\n}", start) + len("\n}")
function = src[start:end]
fields = ["0", "00", "1", "09", "10", "999999999"]
versions = [".".join(v) for v in itertools.product(fields, repeat=3)]
expected = [tuple(map(int, a.split("."))) > tuple(map(int, b.split(".")))
            for a, b in itertools.product(versions, repeat=2)]
pairs = "".join(f"{a} {b}\n" for a, b in itertools.product(versions, repeat=2))
script = function + '\nwhile read -r a b; do if semver_gt "$a" "$b"; then echo 1; else echo 0; fi; done'
result = subprocess.run(["bash", "-eu", "-c", script], input=pairs, text=True,
                        capture_output=True, check=True)
actual = result.stdout.splitlines()
assert not result.stderr, result.stderr
assert actual == [str(int(v)) for v in expected], "comparison disagrees with decimal tuples"
print(f"{len(expected)} decimal-core comparisons agree")
