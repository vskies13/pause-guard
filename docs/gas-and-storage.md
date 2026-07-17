# Gas and storage notes

## Storage layout

- `admin` and `maxValue` are packed into the first storage slot when possible.
- `_paused` is a private boolean changed only by `pause()` and `unpause()`.
- `_values` maps each account to one uint256 value.
- `_known` prevents duplicate entries in `_accounts`.
- `_accounts` is append-only and grows with every new account.

## Write paths

`setValue()` performs one address check, one bound check, and at most one new account append.
`batchSet()` shares the same private `_writeValue()` path, so every item is checked independently.
The batch function returns the number of writes and emits one `BatchApplied` event after the loop.

## View paths

`valueOf()` reads a single mapping slot.
`snapshot()` allocates a result array sized to the input list.
`knownAccounts()` returns the full append-only account list.
`isKnown()` is a cheap way to check whether an account has been written before.

## Practical bounds

Keep batches small on public networks; each new account costs more than an update to an existing account.
The `maxValue` bound protects against accidental oversized values but does not limit the number of accounts.
The pause flag does not clear storage, so values remain readable while the contract is paused.
