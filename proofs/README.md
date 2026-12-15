# Main-branch review, 2026-12-15

Reviewed runner, vendoring, formula verifier, workflow and documentation surfaces at `14d0a9664fc53e39708cca4fccd296c46894aaad`.

Confirmed bug: a pre-existing VERIFY_DIR was assigned to WORK before the existence check. Failure triggered the EXIT trap, recursively deleting that directory. A disposable sentinel reproducer was deleted by main and preserved by the proposed patch. The patch checks existence (including dangling symlinks), uses exclusive mkdir rather than mkdir -p, and assigns ownership only after creation succeeds. No existing directory is adopted.

Lean 4.19.0 checked Cleanup.lean: unowned paths cannot be deleted in the abstract cleanup model, owned failed work is removed, and the original erroneous ownership assignment permits deletion. This does NOT prove Bash, external tools, concurrency or the full repository correct.

Existing offline native suites: local CI 39/39; formula verifier 29/29 before and after the patch. GitHub commands are mocked; no real release or status published. Ruby was stubbed solely for the sentinel preflight reproducer, which exits before syntax validation. Existing suite owns its own fixture mocks.

Remaining boundaries: trusted stage scripts can change process state; pre/post checks do not prove a filesystem remained unchanged between observations. Formula provenance authenticates its producer, not Ruby behavior. Real GitHub attestation, Homebrew installation and macOS were not exercised. Migration patches are proposed snapshots, not active consumers or proofs of those repositories.

Run: `lean proofs/Cleanup.lean`; `bash tests/local-ci.test.sh`; `bash tests/verify-homebrew-formula.test.sh`.
