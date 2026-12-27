# Curvance on Monad: protocol documentation

Curvance is a lending protocol made of isolated two-token markets. This documentation covers the contracts listed in the official bug bounty scope, plus the active oracle pair that the official list omits. It describes behaviour only: it is not an audit and contains no findings.

Read in this order:

1. [The problem](01-problem.md)
2. [The solution and architecture](02-solution-and-architecture.md)
3. [Actors and roles](03-actors-and-roles.md)
4. [Value flows](04-value-flows.md)
5. [Contracts reference](05-contracts-reference.md)
6. [Accounting, pricing and invariants](06-accounting-and-invariants.md)
7. [Deployment and live state](07-deployment.md)
8. [Glossary](08-glossary.md)
9. Open questions: kept locally, not published

## Which code is deployed

The core contracts match the bytecode on Monad mainnet at commit `111fa4f8e`: `BorrowableCToken`, `MarketManagerIsolated`, `DynamicIRM`, `CentralRegistry` and `DAOTimelock`. The oracle and position managers of that commit are **not** the active ones. See `CLAUDE.md` at the root of `curvance-111fa4f8e/` for the full table, and [Deployment](07-deployment.md) for addresses.

## Source convention

Production runs several commits, so a citation is only valid for one worktree.

| Files cited | Worktree |
|---|---|
| `BaseCToken`, `BorrowableCToken`, `MarketManagerIsolated` (MMI), `LiquidityManagerIsolated` (LMI), `DynamicIRM`, `CentralRegistry`, `DAOTimelock` | `curvance-111fa4f8e/` |
| `OracleManager`, `ChainlinkAdaptor`, `BaseOracleAdaptor` | `curvance-be57efa08-oracle/` (active version) |
| `BasePositionManager` | `curvance-d64b7c5a6-posmgr/` |

`BorrowableCToken.sol:L540` means line 540 of that file. Live values were read on 2026-12-27 around Monad block 134,292,835 unless stated otherwise.
