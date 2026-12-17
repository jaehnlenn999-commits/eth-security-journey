# Ethereum Security Journey

Learning Solidity and smart contract security by building, attacking and fixing contracts.
All contracts are deliberately vulnerable demos unless stated otherwise. Do not deploy.

**Stack:** Solidity ^0.8.20, Foundry (forge, cast, anvil)

## Chapters

| Chapter | Topic | Status |
|---|---|---|
| [ch01-basics](ch01-basics) | Storage, events, unit and fuzz tests, first flaw (no access control) | ✅ Done |
| [ch02-access-control](ch02-access-control) | onlyOwner, two-step ownership transfer, fuzz tests, live Anvil run | ✅ Done |
| ch02 (part 2) | tx.origin phishing exploit | Next |
| ch03 | ETH handling and reentrancy | Planned |

## How each chapter works
Build a contract, test it, attack it, fix it, document what was learned.

## Run
`cd chXX-name && forge test -vv`
