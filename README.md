# pause-guard

pause-guard is a single-file Solidity pause guard for learning how access checks and execution guards fit together. It keeps the guard small enough to read in one sitting, while still showing custom errors, events, bounded writes, and batch helpers.

## What it does

- `pause()` stops guarded writes and can only be called by the admin.
- `unpause()` restores writes and reverts if the contract is not paused.
- `paused()` reports the current guard state without changing storage.
- `setValue()` and `batchSet()` are blocked while paused.
- Admin changes and value writes emit events for off-chain indexing.
- `maxValue` is an upper bound for every stored value.

## Edge cases

- Calling `pause()` twice reverts with `AlreadyPaused`.
- Calling `unpause()` while active reverts with `NotPaused`.
- A zero admin address or zero account address reverts with `ZeroAddress`.
- Batch arrays must have the same length or `LengthMismatch` is raised.
- Values above `maxValue` revert with `ValueTooLarge`.
- Unknown accounts read as zero from `valueOf()` and `snapshot()`.

## Quick start

```bash
git clone https://github.com/vskies13/pause-guard.git
cd pause-guard
solc --bin --abi PauseGuard.sol
python3 scripts/compile.py
```

The compile script writes `PauseGuard.bin` and `PauseGuard.abi` into `build/` when `solc` is installed.

## Tests and checks

There is no test framework in this repo. Use the compiler and a local chain:

```bash
solc --bin --abi PauseGuard.sol
python3 scripts/compile.py
```

Deploy `PauseGuard` with an admin address and an initial `maxValue`, then call `pause()` before exercising the guarded write paths.

## Caveats

- The admin is a single address; there is no multisig or timelock in this contract.
- The pause guard protects only functions that use `whenNotPaused`.
- Storage grows with each distinct account, so batch writes are intentionally bounded by gas.
- This is a learning contract, not an audited production guard.
