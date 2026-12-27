# 6. Accounting, pricing and invariants

## How value is measured
- Prices use 18 decimals (1e18 = 1 USD). Token amounts use the token's own decimals.
- Collateral is priced with the lower available price, debt with the higher one (`OracleManager.sol:L611`, `:L638`). With a single adaptor both are the same.
- A cToken price is the underlying price times `exchangeRate` (`OracleManager.sol:L559`).
- Oracle error codes: 0 none, 1 `CAUTION`, 2 `BAD_SOURCE`. Borrowing and redeeming collateral stop at `CAUTION`; liquidation stops only at `BAD_SOURCE` (`MMI:L1277`, `:L1352`, `:L1626`).
- A price is stale when its age exceeds the configured heartbeat (`BaseOracleAdaptor.sol:L250`). `ChainlinkAdaptor` adds a 120-second grace period to it (`ChainlinkAdaptor.sol:L80`).
- Debt of an account = stored debt × current debt index / stored index, rounded up (`BorrowableCToken.sol:L478`).

## Rounding
| Operation | Direction | Who benefits | Source |
|---|---|---|---|
| Deposit: assets to shares | Down | Existing lenders | `BaseCToken.sol:L1169` |
| Mint: shares to assets | Up | Existing lenders | `BaseCToken.sol:L1205` |
| Withdraw: assets to shares | Up | Remaining lenders | `BaseCToken.sol:L1222` |
| Redeem: shares to assets | Down | Remaining lenders | `BaseCToken.sol:L1188` |
| Debt index growth | Up | Lenders | `BorrowableCToken.sol:L857` |
| Protocol fee and fee shares | Up | DAO | `BorrowableCToken.sol:L830`, `:L838` |
| Flash loan fee | Up | Lenders | `BorrowableCToken.sol:L502` |
| Collateral value | Down | Protocol | `LMI:L615` |
| Debt value | Up | Protocol | `LMI:L618` |
| Seized shares | Down | Borrower | `MMI:L1479` |
| Shares needed to cover the debt | Up | Recognises bad debt earlier | `MMI:L1516` |

## Parameters
BPS means 10000 = 100%. Values are listed as wsrUSD / vUSD / savUSD market.

| Parameter | Unit / scale | Live value | Setter | Bound in code |
|---|---|---|---|---|
| `collRatio` | BPS | 9500 / 9000 / 9200 | Market permissions | 9750 correlated, 9696 otherwise |
| `collReqSoft` | BPS | 10300 / 10500 / 10450 | Market permissions | `MAX_COLLATERAL_REQUIREMENT` 23400 |
| `collReqHard` | BPS | 10250 / 10400 / 10350 | Market permissions | Below soft |
| Liquidation incentive, base | BPS of debt | 10125 / 10250 / 10200 | Market permissions | 30% maximum bonus |
| Liquidation incentive, maximum | BPS of debt | 10150 / 10300 / 10250 | Market permissions | Same |
| Close factor, base | BPS of debt | 4000 | Market permissions | 1000 to 5000 |
| `MIN_LOAN_SIZE` | USD, 1e18 | 10 | Constructor | 10 to 100 |
| `interestFee` | BPS of interest | 1000 | Elevated | 6000 |
| `MIN_HOLD_PERIOD` | Seconds | 1200 | Constant | n/a |
| `ADJUSTMENT_RATE` | Seconds | 600 | Constant | n/a |
| `FLASHLOAN_FEE` | BPS | 4 | Constant | n/a |
| Vertex start | 1e18 = 100% utilization | 0.92 / 0.90 / 0.92 | Market permissions | 0.5 to 0.99 |
| Maximum vertex multiplier | 1e18 = 1x | 1 / 10 / 2 | Market permissions | 1 to 50 |
| `vertexMultiplier` | 1e18 = 1x | 1 / 1.019 / 1 | Automatic | Maximum above |

## Invariants
| # | Invariant | Status | Source |
|---|---|---|---|
| 1 | Token balance + `marketOutstandingDebt` ≥ `_totalAssets` | Inferred from `skim` | `BorrowableCToken.sol:L444` |
| 2 | Sum of account debts ≈ `marketOutstandingDebt`, with rounding differences | Inferred from the floor at zero | `BorrowableCToken.sol:L618`, `:L722` |
| 3 | Sum of `collateralPosted` = `marketCollateralPosted` | Inferred | `BaseCToken.sol:L416`, `:L426` |
| 4 | `collateralPosted[user] <= balanceOf(user)` | Inferred | `MMI:L1333` |
| 5 | An account never has collateral and debt in the same cToken | Enforced | `BorrowableCToken.sol:L550`, `:L762` |
| 6 | An account is healthy after every borrow, collateral removal and leverage action | Enforced | `MMI:L1283`, `:L1358` |
| 7 | `_totalAssets` ≥ 77,777 after bad debt | Enforced | `BorrowableCToken.sol:L737` |
| 8 | The exchange rate only falls when bad debt is recognised | Inferred | `BorrowableCToken.sol:L740` |
| 9 | Remaining debt is zero or at least `MIN_LOAN_SIZE` after a repayment | Enforced on repayment only | `MMI:L522` |
