# 1. The problem

## Who has the problem
Two groups:

- Holders of yield-bearing dollar tokens (wsrUSD, vUSD, savUSD) who want to borrow against them, often to buy more and multiply the yield.
- Holders of plain stablecoins (AUSD, USDC) who want to earn interest by lending to the first group.

## What it costs them today
In a shared lending pool, every depositor is exposed to every collateral accepted by the pool. One bad collateral can cause losses for all. To limit this risk, shared pools use conservative borrowing limits, which reduces leverage on closely correlated pairs.

## Why existing alternatives fall short
- A shared pool spreads the loss of one asset to all lenders.
- Manual leverage takes many transactions: borrow, swap, deposit, repeat.
- A fixed liquidation bonus pays liquidators more than needed when a position is only slightly unhealthy.

## The value proposition in one sentence
Each Curvance market holds exactly two tokens, so a loss stays inside that market, and correlated pairs can use high collateral ratios with one-transaction leverage and a graduated liquidation penalty.

*The motivations above are inferred from the design. The two-token isolation is enforced in code: `listTokens` takes exactly two tokens (`MarketManagerIsolated.sol:L721`).*
