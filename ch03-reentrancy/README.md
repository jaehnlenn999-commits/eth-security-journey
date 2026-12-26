# Chapter 3: Reentrancy

**Educational demo. `VulnerableBank` and `ReentrancyAttacker` must never be deployed with real funds.**

## Overview
Three contracts show a reentrancy attack from exploit to fix:
- `VulnerableBank`: pays out before updating its records.
- `ReentrancyAttacker`: re-enters `withdraw()` from its `receive()` function.
- `SecureBank`: fixed with Checks-Effects-Interactions and a reentrancy guard.

## The Bug
`VulnerableBank.withdraw()` sends ETH first and sets `balances[msg.sender] = 0` afterwards. The ETH transfer hands control to the receiver's code, and while that code runs the bank still believes the caller has a full balance.

## The Exploit
1. The attacker deposits 1 ETH.
2. It calls `withdraw()`, the bank sends 1 ETH, and the attacker's `receive()` calls `withdraw()` again.
3. The balance is still 1, so the check passes again, and this repeats until the bank is empty.

With 10 ETH from Alice and Bob in the bank, the attacker's 1 ETH became 11 ETH. The `-vvvv` trace shows 11 nested `withdraw()` calls, and the balance is only zeroed as they unwind.

## The Fix
- **Checks-Effects-Interactions:** check the balance, zero it, then send the ETH. A re-entry now finds a balance of 0 and reverts with `"no balance"`.
- **`nonReentrant` guard:** a lock flag set during `withdraw()` that rejects any nested call.

With the fix, the bank held its funds across repeated attacks, and the attacker's profit was zero.

## Tests
- Exploit drains `VulnerableBank` (bank ends at 0, attacker holds 11 ETH)
- Attack against `SecureBank` reverts and the bank keeps all 10 ETH
- Alice can deposit and withdraw her full balance
- A second withdrawal reverts with `"no balance"`
- Balances stay consistent in the mapping, the user's wallet and the bank after withdrawals

## Live Anvil Experiment
- **One atomic transaction:** the whole attack runs inside a single `attack()` call, in one block. Nobody can intervene midway, so monitoring or a pause button cannot stop it. Only the code can.
- **Deployed code is immutable:** after fixing the source, the old contract on the chain kept its bug until it was redeployed.
- **Wallet vs contract:** the attacker's wallet pays the 1 ETH, and the attacker contract holds the proceeds. Always ask which address actually holds the funds.
- **The ledger can lie:** after the attack, `balances` still listed depositors as owed money the bank no longer had.

## Security Lessons
- External calls hand control to untrusted code.
- Update state before making external calls.
- Guards add defense in depth, but they are not a substitute for correct ordering.
- Test the attack as well as the honest path, and assert that other people's funds are untouched.

## Known Limitations
- The guard uses one global lock, which is fine here but too blunt for larger contracts.
- Only single-function reentrancy is covered. Cross-function and cross-contract reentrancy are not.
- The bank uses a raw `call` with no gas limit or pull-payment pattern.

## Run
```
forge test -vv
```
