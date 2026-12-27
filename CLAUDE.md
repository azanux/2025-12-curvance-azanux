# Curvance on Monad: context for auditing this repository

This is the full Curvance repository at commit `111fa4f8e` (2025-12-16), prepared for a bug bounty. Nothing in `contracts/` was modified.

## What is actually deployed (Monad mainnet, chain id 143)

Compiled bytecode was compared with on-chain bytecode on 2026-12-27, ignoring immutables and metadata.

**Audit these files here. They are the deployed code:**

| File | Deployed as |
|---|---|
| `contracts/market/token/BorrowableCToken.sol` (with `BaseCToken.sol`, `BaseCTokenWithYield.sol`) | 16 listed cTokens, including the three main markets below |
| `contracts/market/isolated/MarketManagerIsolated.sol` (with `LiquidityManagerIsolated.sol`) | All 20 listed market managers |
| `contracts/market/DynamicIRM.sol` | All 40 listed interest rate models |
| `contracts/architecture/CentralRegistry.sol`, `DAOTimelock.sol` | Registry and timelock |

Start with `BorrowableCToken.sol`, which holds the funds, then `MarketManagerIsolated.sol`, which decides who can borrow or be liquidated.

24 older listed cTokens run commit `259501768`. The only source difference found is a `view` keyword in `IMarketManager.canRepayWithReview`.

**Do not treat these files as the active code:**

| Path | Reason |
|---|---|
| `contracts/oracles/` | This version is deployed but no longer used. The active `OracleManager` is `0x65ADF8aE8420A58278De066593E6fF1713A137c5` and its adaptor is `0x42B318abFDE82a43B3685eB65a5863B9367B22e1`, both from commit `be57efa08`. Neither is on the official scope page. |
| `contracts/market/position-management/` | Most deployed position managers come from commit `d64b7c5a6`; the savUSD one comes from `be57efa08`. |
| `contracts/plugins/market/` (zappers) | Deployed zappers are unverified and match no tested commit. |
| `GaugeManager`, `VotingHub`, `RewardManager` and similar | Not on the official scope page. |

## Main listed markets

| Market | MarketManager | Collateral cToken | Debt cToken (AUSD) |
|---|---|---|---|
| wsrUSD/AUSD | `0x627a15859d09C1550e2934991AA95aFc6896e3Ef` | `0x251B67Ae7e90fDc6a7B080Ee601913A8B2746A28` | `0x88e0994E8130EF72bf614CBBcF722839B167c8d1` |
| vUSD/AUSD | `0x2DB9AB1bB00d7000b21A2EbcE7D1a9b91F351E72` | `0x42369AFe4bA4225b800b8024Acc5F14f42A3836C` | `0x4806902Ec0320e5334c2B2679FFB58C830348F1c` |
| savUSD/AUSD | `0x4B0a39eCC3e5A5dA3ce6D492D4D255cD1F0209F7` | `0x2552232caBd544b67eEa900A951346D3272c7c2f` | `0xD1BFEA1728ffe98F515f26082fACfcc3341691D4` |

## Build and proof of concept

On this branch (`quantpulsar`), a plain `forge build` works when `FOUNDRY_TEST` points to `campaign/test` or `tests/bounty`: libraries are vendored in `lib/` and the files that need Redstone are skipped. Curvance's own suite in `tests/` still needs Redstone. Use the `bounty` profile for the fork tests.

```bash
FOUNDRY_PROFILE=bounty forge test --match-path 'tests/bounty/*' -vvv
```

- Start a PoC by copying `tests/bounty/PoC.t.sol`. It forks Monad, imports the real contracts and opens a wsrUSD/AUSD position.
- `MONAD_RPC_URL` overrides the default public RPC.
- Repaying, redeeming and transferring are blocked for 20 minutes after a borrow or a collateral post. After `vm.warp`, forked prices become stale: see `_warpKeepingPrices` in `tests/bounty/ForkSmoke.t.sol`, and justify its use in a real PoC.
- Test on forks only, never on mainnet.

## Property campaigns (fuzzing)

- Write the harness in `campaign/test/`. `tests/bounty/Invariant.t.sol` is a fork example: reuse its handlers and price handling as ideas, not as is.
- When deploying locally, use the live mainnet parameters in `docs-protocol/06-accounting-and-invariants.md`. A violation that needs other parameters may not exist in production.
- Mock only the price feeds. Never mock `BorrowableCToken`, `MarketManagerIsolated` or `DynamicIRM`.
- Replay any violation on a Monad fork, starting from `tests/bounty/PoC.t.sol`.

## Rules and documentation

- `docs-protocol/README.md`: architecture, roles, value flows, invariants, live parameters.
- `known-issues/PROGRAM_RULES_OFFICIAL.md`: official rules. Admin actions, known issues, dust amounts and depegs are excluded.
- `known-issues/KNOWN_FINDINGS_INDEX.md`: 274 titles already reported. Check it before working on a lead.
