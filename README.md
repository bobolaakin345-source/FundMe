# FundMe

A crowdfunding smart contract in Solidity, built and tested with [Foundry](https://book.getfoundry.sh/). It also includes a reentrancy attack demo and its fix.

## Contents

| Path | What it is |
|------|-----------|
| `src/FundMe.sol` | Accepts ETH funding with a minimum USD value (via Chainlink price feed). The owner can withdraw. |
| `src/PriceConverter.sol` | Converts ETH amounts to USD using a Chainlink `AggregatorV3Interface`. |
| `src/vulnerable/VulnerableVault.sol` | **Intentionally insecure** vault that updates balances after the external call. |
| `src/attacker/Attack.sol` | Exploit contract that re-enters `withdraw()` to drain the vault. |
| `src/SafeVault.sol` | Fixed vault that zeroes the balance before sending ETH. |
| `test/FundMe.t.sol` | Unit tests for funding, withdrawal, and gas comparison. |
| `test/ReentrancyTest.t.sol` | Shows the exploit draining `VulnerableVault` and `SafeVault` blocking it. |

## FundMe features

- Minimum funding amount enforced in USD using a Chainlink ETH/USD price feed
- Tracks funders and amounts funded
- Owner-only `withdraw()` and a gas-optimized `cheaperWithdraw()` that reads the funders array into memory once
- Tests use a `MockV3Aggregator`, so no network is needed

## Reentrancy demo

> **Warning:** `VulnerableVault` and `Attack` are intentionally insecure and exist for learning only. Never use them in production.

**The bug:** `VulnerableVault.withdraw()` sends ETH with `call` *before* setting the caller's balance to zero. A malicious contract's `receive()` function can call `withdraw()` again while its balance is still non-zero.

**The attack:** In the test, another user deposits 5 ETH. `Attack` deposits 1 ETH, calls `withdraw()`, and keeps re-entering until the vault is empty, ending with 6 ETH.

**The fix:** `SafeVault` follows checks-effects-interactions: it sets the
