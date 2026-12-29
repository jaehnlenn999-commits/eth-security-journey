# Chapter 4: ERC-20 Tokens

**Educational demo. `NaiveVault` is deliberately vulnerable and must never be deployed.**

## Overview
A minimal ERC-20 token built from scratch, plus two classic token-handling bugs:
- `MyToken`: transfer, approve, transferFrom, plus `increaseAllowance` and `decreaseAllowance`.
- `NaiveVault`: ignores the return value of `transferFrom`.
- `SecureVault`: the fixed version, which reverts if the token transfer fails.
- `FalseToken`: a test token whose `transferFrom` returns `false` and moves nothing.

## How a Token Works
A token is a contract with a mapping of balances. Nothing sits "in a wallet", only a number in a mapping. `approve` lets a spender use up to an amount of your tokens, and `transferFrom` is how the spender uses that allowance.

## Bug 1: Approval Race
`approve` overwrites the allowance without knowing whether the old one was already spent. If Alice lowers Bob's allowance from 100 to 50, Bob can front-run: spend the old 100, let the new `approve(50)` land, then spend 50 more. Total 150, though Alice never intended more than 100.

**Fix:** `increaseAllowance` and `decreaseAllowance` change the allowance relative to its current value. `decreaseAllowance` reverts with `"decreased allowance below zero"` if the allowance was already spent.

## Bug 2: Unchecked Return Value
Some tokens return `false` on failure instead of reverting. `NaiveVault.deposit` ignores that result and still credits the user, so someone with no tokens can be credited 1000 ether the vault never received.

**Fix:** `SecureVault` wraps the call in `require(..., "transfer failed")`. The same deposit now reverts and credits nothing.

## Tests
- Transfer moves tokens, and transfers above the balance revert
- `approve` then `transferFrom` works, and spending above the allowance reverts
- Transfers and `transferFrom` to the zero address revert
- Fuzz test: a transfer preserves the combined balance of sender and receiver
- `increaseAllowance` adds to the allowance
- `decreaseAllowance` subtracts, and reverts below zero
- Exploit: `NaiveVault` accepts a failed transfer
- Defense: `SecureVault` rejects a failed transfer

## Security Lessons
- Check the return value of every token call, or use a library that does.
- Never overwrite an allowance blindly. Change it relative to its current value.
- A `require` on the return value is not enough for every token. Some, like USDT, return nothing at all, and `SafeERC20` handles both cases.
- Fee-on-transfer tokens deliver less than the amount sent, so a vault should credit what it actually received.

## Known Limitations
- `MyToken` has no minting, burning or permit support.
- `SecureVault` trusts the `amount` argument and does not measure the real balance change, so fee-on-transfer tokens would still be over-credited.
- No reentrancy protection, since ERC-777-style hooks are not covered.

## Run
```
forge test -vv
```
