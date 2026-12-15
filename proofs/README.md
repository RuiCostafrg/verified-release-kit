# Main-branch review, 2026-12-15

Reviewed runner, vendoring, formula verifier, workflow and documentation surfaces at `14d0a9664fc53e39708cca4fccd296c46894aaad`.

Confirmed bug: a pre-existing VERIFY_DIR was assigned to WORK before the existence check. Failure triggered the EXIT trap, recursively deleting that directory. A disposable sentinel reproducer was deleted by main and preserved by the proposed patch. The patch checks existence (including dangling symlinks), uses exclusive mkdir rather than mkdir -p, and assigns ownership only after creation succeeds. No existing directory is adopted.

Lean 4.19.0 checked Cleanup.lean: unowned paths cannot be deleted in the abstract cleanup model, owned failed work is removed, and the original erroneous ownership assignment permits deletion. This does NOT prove Bash, external tools, concurrency or the full repository correct.

Existing offline native suites: local CI 39/39; formula verifier 29/29 before and after the patch. GitHub commands are mocked; no real release or status published. Ruby was stubbed solely for the sentinel preflight reproducer, which exits before syntax validation. Existing suite owns its own fixture mocks.

Remaining boundaries: trusted stage scripts can change process state; pre/post checks do not prove a filesystem remained unchanged between observations. Formula provenance authenticates its producer, not Ruby behavior. Real GitHub attestation, Homebrew installation and macOS were not exercised. Migration patches are proposed snapshots, not active consumers or proofs of those repositories.

Run: `lean proofs/Cleanup.lean`; `bash tests/local-ci.test.sh`; `bash tests/verify-homebrew-formula.test.sh`.

## Extended source-linked check

`Triples.lean` checks irreflexivity, transitivity and equivalence to numeric radix ordering for the verifier's three decimal version components, after its input validation. The nine-digit bound on each lower component comes from the source regex. This is a deliberately bounded stable numeric version core, not full SemVer or a proof of the Bash parser. The companion differential test extracts the actual Bash function and compares 46,656 inputs to Python decimal tuple ordering (including leading zeros and 999999999).

| Executable surface | Evidence | Not proved |
| --- | --- | --- |
| Formula verifier | Lean ownership and numeric order models; native offline suites and direct differential replay | Bash translation, Ruby behavior, GitHub attestations, filesystem races |
| Local CI runner | Existing real-Git and mock-CLI suite | Bash state transitions, status delivery, transient work-tree changes |
| Vendoring | Existing local-CI suite exercises copy and drift detection | File transfer and drift detection for arbitrary directory layouts |
| Reusable workflow | Static review | Actions runtime, checkout outputs, artifact transfer |
| Migration/pilot samples, legacy probes and mutation harness | Scope inventory; not production entry points | Independent end-to-end proofs or replay against consumer repos |

Run `lean proofs/Triples.lean` and `python3 proofs/semver-test.py`. Lean version used: 4.19.0.

## Local CI stage sequencing

`StageTrace.lean` checks four propositions for arbitrarily long abstract step lists: offline never attempts success signoff, attempted success is eligible, rejection blocks later attempts, and an entirely eligible sequence yields the entire sequence. The executable check `python3 proofs/stage-replay.py` runs the actual runner-loop text and posting functions with instrumented observation boundaries. On main at `14d0a966`, all 2,050 two-stage combinations matched the independent rules: clean/dirty and HEAD unchanged/moved at each observation, stage success/failure, both modes, plus posting failure with eligible stages. The test checks exit status and exact attempted create/fail call order; all external calls are local shims. Proof and replay cover snapshots and attempted statuses, not filesystem changes between observations, real GitHub delivery, or arbitrary Bash.
