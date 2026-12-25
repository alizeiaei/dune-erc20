# Dune Token (DUNE)

A fixed-supply ERC-20 built with Solidity, Foundry and OpenZeppelin Contracts 5.4.0.
This portfolio exercise runs in a local test VM. It needs no wallet, funds or RPC endpoint.

## Client brief

Create exactly 1,000,000 DUNE with 18 decimals. Send the entire supply to a treasury
specified at deployment. The deployer can be a different account. Nobody can mint more,
freeze transfers, collect transfer fees or upgrade the contract. Reject the zero address
as the treasury.

## Run locally

Install [Foundry](https://getfoundry.sh/introduction/installation/) and run these commands
from the project root. Forge downloads Solidity 0.8.28 on its first run if missing.
The OpenZeppelin sources are included under `lib/`. No npm install is needed.

```sh
./check.sh -vv
./check.sh --match-test testTransfer25 -vvvv
```

The wrapper uses the local Forge and solc binaries if both exist in the ignored
`.tools/` folder. Otherwise it runs the Forge installation on your PATH.
The second command prints the call trace for one transfer. Every test starts fresh.

## Read the transfer trace

The treasury sends 25 DUNE to Bob. The contract stores integers, so 25 DUNE
is represented as `25 * 10**18` base units.

| Account | Before (DUNE) | After (DUNE) |
| --- | ---: | ---: |
| Treasury | 1,000,000 | 999,975 |
| Bob | 0 | 25 |
| Total supply | 1,000,000 | 1,000,000 |

## Review guide

- [Contract](src/DuneToken.sol) defines the token metadata and the one-time mint.
- [Tests](test/DuneToken.t.sol) check metadata, initial allocation, zero addresses,
  insufficient balance, direct transfers, delegated payments and overspending.
  A fuzz test also checks supply conservation for 256 generated transfer amounts.
- [Dependency notes](lib/openzeppelin-contracts/README.md) identify the exact upstream release.

## Practice change

In `testShopCanSpendPartOfAllowance`, change the approved amount from 10 DUNE to 15 DUNE.
Keep the payment at 4 DUNE. Predict the remaining allowance, run the test, then update
the expected result and rerun the suite. No change to the contract is needed.

This is a local learning project. It has not been independently audited or deployed to a public chain.
