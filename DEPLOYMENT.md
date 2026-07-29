# Deployment checklist

1. Compile with `solc >= 0.8.20`:
   `solc --bin --abi PauseGuard.sol`
2. Run the local compile wrapper:
   `python3 scripts/compile.py`
3. Confirm `build/PauseGuard.bin` and `build/PauseGuard.abi` exist.
4. Deploy `PauseGuard` with two constructor arguments:
   - `initialAdmin`: the address that will pause and unpause.
   - `initialMaxValue`: the largest value accepted by guarded writes.
5. Verify the deployed `admin()` and `maxValue()` values.
6. Call `pause()` and confirm `paused()` returns `true`.
7. Confirm a guarded write reverts while paused.
8. Call `unpause()` and confirm a guarded write succeeds.
9. Transfer admin only after the new address is confirmed.
10. Keep the pause and unpause transactions in the deployment log.

## Safety checks

- Use a multisig or timelock as `initialAdmin` for production deployments.
- Test the pause path on a local chain before broadcasting.
- Do not reuse the same admin key across unrelated deployments.
- Record the compiler version and source hash in the release notes.
