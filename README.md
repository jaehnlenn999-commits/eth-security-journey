# Ethereum Security Journey

Learning Solidity and smart contract security by building, attacking and fixing contracts.
All contracts are deliberately vulnerable demos unless stated otherwise. Do not deploy with real funds.

**Stack:** Solidity ^0.8.20, Foundry (forge, cast, anvil)

## Chapters

| Chapter | Topic | Status |
|---|---|---|
| [ch01-basics](ch01-basics) | Storage, events, unit and fuzz tests, first flaw (no access control) | ✅ Done |
| [ch02-access-control](ch02-access-control) | onlyOwner, two-step ownership, `tx.origin` phishing exploit, live Anvil run | ✅ Done |
| [ch03-reentrancy](ch03-reentrancy) | ETH handling, reentrancy exploit, CEI and reentrancy guard | ✅ Done |
| [ch04-tokens](ch04-tokens) | ERC-20 from scratch, approval race, unchecked return values | ✅ Done |
| [ch05-math](ch05-math) | Rounding, precision, overflow, first-depositor inflation attack | ✅ Done |
| ch06 | Invariant testing | Next |
| ch07 | Randomness, time manipulation, denial of service | Planned |
| ch08 | Proxies and upgrades | Planned |
| ch09 | DeFi: AMMs, oracle manipulation, flash loans | Planned |
| ch10 | Auditing: Slither, Echidna, writing a report | Planned |

## How each chapter works
Build a contract, test it, attack it, fix it, document what was learned. Vulnerable and fixed versions are kept in the git history and, from Chapter 3, side by side.

## Run
`cd chXX-name && forge test -vv`
