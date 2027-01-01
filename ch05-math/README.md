# Chapter 5: Math, Rounding and Precision

**Educational demo. `ShareVault` is deliberately vulnerable and must never be deployed.**

## Contents
- `RewardMath`: precision loss and overflow demos
- `ShareVault`: vulnerable share-based vault
- `SecureShareVault`: fixed version
- `MockERC20`: test token with open minting (tests only)
- `IERC20`: shared interface

## 1. Precision: Order of Operations
Integer division rounds down and discards the remainder. Dividing first loses value:

| Calculation (amount 199, rate 10%) | Result |
|---|---|
| `(amount / 100) * rate` | 10 |
| `(amount * rate) / 100` | 19 |

Dividing first returned almost half the correct reward with no error. Multiply before you divide.

## 2. Overflow
Solidity 0.8 reverts on overflow (panic `0x11`). Inside an `unchecked` block the same addition wraps around:
- `addChecked(max, 1)` reverts
- `addUnchecked(max, 1)` returns `0`

## 3. First-Depositor Inflation Attack
The vault mints shares as `amount * totalShares / totalAssets`, where `totalAssets` is the vault's real token balance. That balance can be raised by sending tokens directly, without minting any shares.

1. The attacker deposits 1 wei and receives 1 share.
2. The attacker donates 10,000 ether directly to the vault. One share is now backed by 10,000 ether.
3. The victim deposits 5,000 ether and gets `5000e18 * 1 / 10000e18` = **0 shares** (rounded down).
4. The attacker redeems 1 share and takes everything, including the victim's 5,000 ether.

## 4. The Fix
`SecureShareVault` changes three things:
- The first deposit must exceed `MIN_SHARES` (1000).
- The first 1000 shares are locked at `address(0)` forever, so the attacker can never own 100% of the supply. Inflating the price now costs far more than it returns.
- Any deposit that would mint zero shares reverts with `"zero shares"`, so the victim keeps their tokens.

## Tests
**RewardMath**
- Divide-first vs multiply-first (10 vs 19)
- Checked addition reverts on overflow
- Unchecked addition wraps to 0
- Fuzz tests for checked addition and for multiply-first never being below divide-first

**ShareVault (exploit)**
- `test_FirstDepositorInflationAttack`: the victim receives 0 shares and the attacker captures their deposit

**SecureShareVault (defense)**
- `test_FirstDepositBelowMinimumReverts`
- `test_FirstDepositorSharesAreLocked`
- `test_InflatedExchangeRateRejectsVictimDeposit`

## Security Lessons
- Order of operations changes financial results. Multiply first, divide last.
- Know where checked arithmetic is turned off.
- A vault that prices shares from its raw token balance can be manipulated by direct donations.
- Rounding must never silently give a depositor nothing. Revert instead.
- Assert real token balances in tests, not just internal accounting.

## Known Limitations
- The lock-shares fix is economic, not absolute. Production vaults such as OpenZeppelin's ERC-4626 use virtual shares and assets (a decimals offset).
- `withdraw` rounds down, which favors the vault. That is correct, but it is not tested for rounding dust.
- The vault credits `amount` on deposit, so fee-on-transfer tokens would be over-credited (see Chapter 4).
- No reentrancy protection (see Chapter 3).

## Run
```
forge test -vv
```
