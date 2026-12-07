## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
# Chapter 1: SimpleStorage

**Vulnerable demo. Do not deploy.**

## What it does
Stores a single `uint256` and emits a `ValueChanged` event whenever it is updated.

## Tests (7, all passing)
- Storing and retrieving a value
- Storing zero
- Updating a previously stored value
- Initial state is zero
- Fuzz test: store/retrieve consistency across 256 random inputs
- Event emission: `ValueChanged` fires with the correct value
- Access control flaw: `test_AnyoneCanOverwrite`

## Flaw found
`set()` has no access control, so any address can overwrite the stored value. `test_AnyoneCanOverwrite` proves it by using `vm.prank` to set the value from an unrelated address.

## Run
`forge test -vv`

## Next
Chapter 2: fix this with `onlyOwner` and explore `tx.origin` pitfalls.
