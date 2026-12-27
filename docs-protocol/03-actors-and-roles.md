# 3. Actors and roles

Role membership was read on-chain on 2026-12-27.

## Summary
| Actor | Type | How one becomes it | Trust level | Powers | Limits enforced in code |
|---|---|---|---|---|---|
| Lender | Anyone | `deposit` | None | Deposit, redeem | Available cash, transfer checks |
| Borrower | Anyone | Post collateral, `borrow` | None | Borrow, repay | Collateral ratio, debt cap, minimum loan, 20-minute hold |
| Liquidator | Anyone | Call `liquidate` | None | Repay unhealthy debt, receive collateral | Close factor, incentive, no self-liquidation |
| Flash borrower | Contract | Implement `onFlashLoan` | None | Borrow the cToken balance within one call | Must return amount plus 0.04% |
| Delegate | Any address | User calls `setDelegateApproval` | Trusted by that user | Borrow, post, redeem for the user | Only for users who approved it |
| Position manager | Contract | Added by market permissions | Trusted by the market | Borrow or withdraw before the health check | Health and slippage checked afterwards |
| Auction caller | Contract | Elevated permissions | Semi-trusted | Set a transient incentive and close factor | Configured minimum and maximum |
| Market permissions | Address | Elevated permissions | Trusted | Risk parameters, caps, pauses | Bounds in `updateTokenConfig` |
| DAO | Safe 3/5 | Registry | Trusted | Collect excess and fees, propose to the timelock | Timelock delay for elevated actions |
| Timelock | Contract | Registry | Trusted | Elevated actions | 5-day minimum delay |
| Emergency council | Safe 4/5 | Registry | Fully trusted | Elevated actions, replace the timelock | No delay |

## Lender
- **Who:** any address.
- **Can call:**
  | Function | Effect | Source |
  |---|---|---|
  | `deposit`, `mint` | Assets in, shares out | `BaseCToken.sol:L534`, `:L548` |
  | `withdraw`, `redeem` | Shares burned, assets out | `BaseCToken.sol:L562`, `:L578` |
  | `transfer`, `transferFrom` | Move shares | `BaseCToken.sol:L609`, `:L628` |
- **Bounded by:** `assetsHeld()` for borrowable tokens (`BorrowableCToken.sol:L1031`).
- **Cannot:** withdraw cash that is currently lent out.

## Borrower
- **Who:** any address with posted collateral.
- **Can call:**
  | Function | Effect | Source |
  |---|---|---|
  | `depositAsCollateral`, `postCollateral` | Shares become collateral | `BaseCToken.sol:L233`, `:L325` |
  | `borrow` | Assets out, debt up | `BorrowableCToken.sol:L166` |
  | `repay` | Assets in, debt down | `BorrowableCToken.sol:L282` |
  | `removeCollateral`, `redeemCollateral` | Collateral released | `BaseCToken.sol:L351`, `:L296` |
- **Bounded by:** health check (`MMI:L1271`), debt cap (`MMI:L1253`), collateral cap, `MIN_LOAN_SIZE`, hold period.
- **Cannot:** repay, redeem or transfer within 20 minutes of the last borrow or collateral post.

## Liquidator
- **Who:** any address other than the liquidated account.
- **Can call:**
  | Function | Effect | Source |
  |---|---|---|
  | `liquidate` | Repays as much debt as allowed | `BorrowableCToken.sol:L333` |
  | `liquidateExact` | Repays chosen amounts | `BorrowableCToken.sol:L306` |
- **Bounded by:** `lFactor > 0`, close factor (`MMI:L1471`), strictly ascending accounts (`MMI:L605`).
- **Cannot:** liquidate itself (`MMI:L598`).

## Flash borrower
- **Can call:** `flashLoan` (`BorrowableCToken.sol:L359`).
- **Bounded by:** repayment of principal plus `FLASHLOAN_FEE` = 4 basis points, rounded up (`:L501`).

## Delegate
- **Can call:**
  | Function | Effect | Source |
  |---|---|---|
  | `borrowFor` | Borrow against the user's collateral | `BorrowableCToken.sol:L194` |
  | `redeemFor`, `redeemCollateralFor` | Redeem the user's shares to any receiver | `BaseCToken.sol:L595`, `:L313` |
  | `postCollateralFor`, `removeCollateralFor`, `depositAsCollateralFor` | Manage the user's collateral | `BaseCToken.sol:L338`, `:L363`, `:L262` |
  | `leverageFor`, `deleverageFor` | Manage leverage | `BasePositionManager.sol:L279`, `:L344` |
- **Bounded by:** per-user approval index, which the user can increment to revoke all delegates.

## Position manager
- **Can call:** `borrowForPositionManager` (`BorrowableCToken.sol:L237`), `withdrawByPositionManager` (`BaseCToken.sol:L196`), `depositAsCollateral` for another receiver (`BaseCToken.sol:L237`).
- **Bounded by:** `isPositionManager` in the market, then a health check after the callback.
- **Cannot:** act for an account other than the caller unless the caller is a delegate (`BasePositionManager.sol:L284`).

## Auction caller
- **Can call:** `unlockAuctionForMarket` (`CentralRegistry.sol:L1249`), `setTransientLiquidationConfig` (`MMI:L1101`).
- **Bounded by:** the incentive and close factor ranges of the token. Values live in transient storage and vanish after the transaction.

## Market permissions
- **Who:** the timelock, the emergency council, and at least `0x1482192DeB828a870f7E9B99d75D1DaFda973e4c`.
- **Can call:** `listTokens`, `updateTokenConfig` (ratios, incentives and caps), pauses, `addPositionManager`, `removePositionManager` (`MMI:L721-L1091`); price guards (`BaseOracleAdaptor.sol:L112`).
- **Bounded by:** `MAX_COLL_RATIO` 97.5% correlated and 96.96% uncorrelated (`LMI:L203-L207`), `MAX_LIQUIDATION_INCENTIVE` 30% (`MMI:L102`).

## DAO
- **Who:** `0x0Acb7eF4D8733C719d60e0992B489b629bc55C02`, Safe 3 of 5.
- **Can call:** `skim` (`BorrowableCToken.sol:L426`), `withdrawFees` (`CentralRegistry.sol:L350`), `setLinkedToken` once per rate model (`DynamicIRM.sol:L271`), propose and execute in the timelock (`DAOTimelock.sol:L64-L66`).
- **Cannot:** call elevated functions directly.

## Timelock
- **Who:** `0x2677738657F27e1A3591E00AD7E5a78807688C08`, delay 432,000 seconds.
- **Can call:** every elevated function, including `setIRM`, `setInterestFee`, `setOracleManager`, `addMarketManager`.

## Emergency council
- **Who:** `0x379D4a8FBc23A8Fd8c2b3738Dbf1fEBe9a64399c`, Safe 4 of 5.
- **Can call:** the same elevated functions without delay, plus `transferTimelockPermissions` and `transferEmergencyCouncil` (`CentralRegistry.sol:L801`, `:L855`).
