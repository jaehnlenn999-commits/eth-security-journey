# Chapter 2: Access Control

**Educational demo. Do not deploy.**

## Overview
`OwnedStorage` stores a single `uint256`. Anyone can read it, but only the current owner can change it or start an ownership transfer.

## Why Two-Step Ownership Transfer?
A one-step transfer replaces the owner immediately. Passing `address(0)` or a mistyped address can permanently lock all privileged functions.

The two-step pattern splits it in two:
1. The current owner nominates a pending owner (`transferOwnership`).
2. The pending owner explicitly accepts (`acceptOwnership`).

Ownership only changes when the intended recipient proves they control their address.

## Tests
- Initial owner is the deployer
- Owner can set the value
- Non-owners cannot set the value
- Transfers to `address(0)` are rejected
- Ownership changes only after the pending owner accepts
- New owner can set the value; the previous owner cannot
- A wrongly proposed address never gains control once the proposal is corrected
- Fuzz test: `testFuzz_NonOwnerCannotTransfer(address caller)` shows no arbitrary non-owner can start a transfer

## Live Anvil Experiment
Deployed locally with Anvil and interacted with Foundry's `cast`:
- **Private key vs address:** the key signs transactions; the address is what the contract sees as `msg.sender`.
- **Storage is public:** `private` only blocks other contracts. `cast storage $C 1 --rpc-url $RPC` reads the "private" value directly.
- **Calls vs transactions:** `cast call` reads state for free; `cast send` signs and submits a state change.
- **Access control in practice:** after transfer and acceptance, the new owner could write and the old owner was rejected.

## Security Lessons
- Enforce access control in the contract, never in the frontend.
- Validate addresses and require explicit acceptance on ownership transfers.
- `private` variables are not secret on a public blockchain.
- Test both authorized actions and unauthorized attempts.

## Known Limitations
- The owner can't cancel a pending transfer except by nominating someone else.
- No `renounceOwnership`, so the contract can't be made ownerless on purpose.
- One compromised owner key controls everything (no multisig or timelock).

## Run
```
forge test -vv
```
