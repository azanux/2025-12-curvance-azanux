# 2. The solution and architecture

## The mechanism in plain words
A lender deposits AUSD and receives share tokens (cAUSD) whose value grows with interest. A borrower deposits wsrUSD, posts the resulting shares as collateral, and borrows AUSD. If the collateral value falls too close to the debt, anyone can repay part of the debt and take collateral at a discount. If the collateral cannot cover the debt, the lenders of that market absorb the loss.

## The mechanism precisely
- **Shares.** `shares = assets * totalSupply / totalAssets`, rounded down (`BaseCToken.sol:L1169`). `totalAssets` is an internal counter, not the token balance, so a direct token transfer does not change the share price.
- **Borrow limit.** The sum of collateral value × `collRatio` must cover the debt (`LiquidityManagerIsolated.sol:L382`). `collRatio` is in basis points (10000 = 100%).
- **Liquidation threshold.** Collateral is divided by two requirements to obtain `cSoft` and `cHard` (`LiquidityManagerIsolated.sol:L633`). The liquidation factor `lFactor` is 0 when `cSoft >= debt`, 1e18 when `debt >= cHard`, and linear in between (`:L567`).
- **Liquidation size and penalty.** Both grow with `lFactor` (`MarketManagerIsolated.sol:L1448-L1456`).
- **Interest.** `DynamicIRM` applies a base slope below the vertex and a steeper slope above it. The steep slope is multiplied by `vertexMultiplier`, which moves each 10-minute period (`DynamicIRM.sol:L135`, `:L601`).

## Components
```mermaid
flowchart LR
  user["User"] -->|"deposit, borrow, repay"| ct["BorrowableCToken"]
  liq["Liquidator"] -->|"liquidate"| ct
  user -->|"leverage"| pm["Position manager"]
  pm -->|"borrowForPositionManager"| ct
  ct -->|"canBorrow, canRedeem, canLiquidate"| mm["MarketManagerIsolated"]
  ct -->|"adjustedBorrowRate"| irm["DynamicIRM"]
  mm -->|"getPricesForMarket"| om["OracleManager"]
  om -->|"getPrice"| ad["ChainlinkAdaptor"]
  ad -->|"latestRoundData"| feed["Price feed"]
  cr["CentralRegistry"] -.->|"roles and addresses"| mm
  cr -.->|"roles and addresses"| ct
  tl["DAOTimelock"] -->|"elevated actions"| cr
```

| Component | Role | File |
|---|---|---|
| `BorrowableCToken` | Holds assets, shares, posted collateral and debt | `market/token/BorrowableCToken.sol` |
| `MarketManagerIsolated` | Risk checks, caps, pauses, liquidation maths | `market/isolated/MarketManagerIsolated.sol` |
| `DynamicIRM` | Borrow rate | `market/DynamicIRM.sol` |
| `OracleManager` | One or two price sources per asset, error codes | `oracles/OracleManager.sol` |
| Position managers | Leverage and deleverage with swaps | `market/position-management/` |
| Zappers | Swap then deposit or repay | `plugins/market/` |
| `CentralRegistry` | Permissions and core addresses | `architecture/CentralRegistry.sol` |

## Upgradeability and pausing
- The contracts are not proxies. A change means deploying a new contract and pointing the registry or market to it (for example `setOracleManager`, `CentralRegistry.sol:L473`).
- Market permissions can pause mint, collateralization, borrow, redeem, transfer and liquidation (`MarketManagerIsolated.sol:L977-L1040`). No function pauses `repay`.

## Key design choices
| Choice | Reason | Source |
|---|---|---|
| A user cannot hold posted collateral and debt in the same cToken | Keeps the collateral and debt sides separate | `BorrowableCToken.sol:L550`, `:L762` |
| 20-minute hold after posting collateral or borrowing | Blocks same-block deposit, borrow and exit | `MarketManagerIsolated.sol:L115`, `:L1651` |
| Liquidated accounts must be strictly ascending | Rejects duplicates | `MarketManagerIsolated.sol:L605` |
| 77,777 units of underlying locked at launch | Prevents an empty-market share price | `BaseCToken.sol:L89`, `:L1114` |
| Bad debt reduces `totalAssets` at once | No queue of unpaid debt | `BorrowableCToken.sol:L735` |
