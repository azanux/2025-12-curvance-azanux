# 4. Value flows

## Where value sits at rest
| Holder | Asset | Accounted by | Source |
|---|---|---|---|
| Each cToken | Its underlying asset | `_totalAssets`, `marketOutstandingDebt` | `BorrowableCToken.sol:L510` |
| User | cToken shares | `balanceOf` | Solady ERC20 |
| User, locked | Posted shares (still in the user's balance) | `collateralPosted`, `marketCollateralPosted` | `BaseCToken.sol:L909` |
| DAO | Fee shares, skimmed excess | `balanceOf` | `BorrowableCToken.sol:L845` |

Market managers, rate models and oracles hold no assets. Position managers and zappers hold assets only during a call.

## Flow 1: deposit
- **Trigger:** `deposit`, `mint`, `depositAsCollateral`, `depositAsCollateralFor` (`BaseCToken.sol:L534`, `:L548`, `:L233`, `:L262`)
- **Preconditions:** token listed, mint not paused, shares not zero.
- **Steps:** accrue interest; compute shares; `canMint`; pull assets; mint shares; optionally post them as collateral.
- **Token movements:**
  | From → To | Token | Amount |
  |---|---|---|
  | Caller → cToken | Underlying | `assets` |
  | Mint → receiver | cToken | `shares`, rounded down |
- **Accounting changes:** `_totalAssets += assets`; with collateral, `collateralPosted += shares` and the hold timer restarts.

## Flow 2: borrow
- **Trigger:** `borrow`, `borrowFor` (`BorrowableCToken.sol:L166`, `:L194`)
- **Preconditions:** health after the borrow, debt cap, enough cash, no collateral posted in the same cToken.
- **Token movements:** cToken → receiver, underlying, `assets` (`:L565`).
- **Accounting changes:** `_debtOf` and `marketOutstandingDebt` increase; the hold timer restarts.

```mermaid
sequenceDiagram
  participant B as Borrower
  participant C as Debt cToken
  participant M as MarketManager
  participant O as OracleManager
  B->>C: borrow(assets, receiver)
  C->>C: accrue interest
  C->>M: canBorrowWithNotify
  M->>O: getPricesForMarket
  O-->>M: prices
  M-->>C: ok or revert
  C->>B: transfer underlying
```

## Flow 3: repay
- **Trigger:** `repay`, `repayFor` (`BorrowableCToken.sol:L282`, `:L292`). `assets = 0` means the full debt.
- **Preconditions:** hold period elapsed; remaining debt is zero or at least `MIN_LOAN_SIZE`.
- **Token movements:** payer → cToken, underlying, `assets` (`:L598`).
- **Accounting changes:** both debt counters decrease. The global counter stops at zero (`:L618`).
- **Note:** a full repayment does not read the price (`MMI:L505`).

## Flow 4: withdraw
- **Trigger:** `withdraw`, `redeem`, `withdrawCollateral`, `redeemCollateral` and the `For` variants (`BaseCToken.sol:L562-L595`, `:L282-L313`)
- **Preconditions:** allowance or delegation, enough cash, transfers allowed, hold period, health if collateral is released.
- **Token movements:** cToken → receiver, underlying (`:L998`); shares burned (`:L991`).
- **Accounting changes:** `_totalAssets` decreases. Uncommitted shares are used before collateral, except in the `Collateral` variants (`MMI:L1318-L1335`).

## Flow 5: liquidation
- **Trigger:** `liquidate`, `liquidateExact` (`BorrowableCToken.sol:L333`, `:L306`)
- **Preconditions:** not paused, `lFactor > 0`, valid prices.
- **Token movements:**
  | From → To | Token | Amount |
  |---|---|---|
  | Liquidator → debt cToken | Debt asset | `debtRepaid` (`:L682`) |
  | Borrower → liquidator | Collateral cToken shares | `liquidatedShares` (`BaseCToken.sol:L420`) |
- **Accounting changes:** debt falls by repaid amount plus bad debt; `_totalAssets` falls by bad debt (`BorrowableCToken.sol:L740`).

```mermaid
sequenceDiagram
  participant L as Liquidator
  participant D as Debt cToken
  participant M as MarketManager
  participant K as Collateral cToken
  L->>D: liquidate(accounts, collateralToken)
  D->>M: canLiquidate
  M-->>D: debt repaid, shares, bad debt
  L->>D: transfer debt asset
  D->>K: seize(shares, liquidator, accounts)
  K->>M: canSeize
  K->>L: transfer shares
```

## Flow 6: flash loan
- **Trigger:** `flashLoan` (`BorrowableCToken.sol:L359`)
- **Token movements:** cToken → caller `assets` (`:L371`), then caller → cToken `assets + fee` (`:L375`).
- **Accounting changes:** `_totalAssets += fee` (`:L382`).
- **Note:** the function has no `nonReentrant` modifier and is limited by the token balance, not by `assetsHeld()`.

## Flow 7: leverage
- **Trigger:** `depositAndLeverage`, `leverage`, `leverageFor` (`BasePositionManager.sol:L216`, `:L247`, `:L279`)
- **Token movements:** optional user deposit (`:L119`); debt cToken → position manager; fee → DAO (`:L610`); swap; collateral → collateral cToken for the user; remainder → user (`:L427`).
- **Checks after:** health (`BorrowableCToken.sol:L269`), then net value slippage (`BasePositionManager.sol:L158`).

## Flow 8: deleverage
- **Trigger:** `deleverage`, `deleverageFor` (`BasePositionManager.sol:L313`, `:L344`)
- **Token movements:** collateral cToken → position manager; fee → DAO; swap; repayment through `repayFor` (`:L510`); remainders → user (`:L515`, `:L522`, `:L532`).
- **Checks after:** share balance unchanged apart from the redeemed shares (`BaseCToken.sol:L1040`), health, then slippage.

## Flow 9: interest and protocol fee
- **Trigger:** any state-changing cToken call, or `accrueIfNeeded` (`BaseCToken.sol:L736`)
- **Token movements:** none. Fee shares are minted to the DAO (`BorrowableCToken.sol:L845`).
- **Accounting changes:** debt, debt index and `_totalAssets` grow by the vested interest (`:L850-L862`).

## Flow 10: DAO recovery
- **Trigger:** `skim` (`BorrowableCToken.sol:L426`), DAO only.
- **Token movements:** cToken → DAO, `balance + debt - _totalAssets`.

## Flow 11: market launch
- **Trigger:** `listTokens` (`MMI:L721`), market permissions, which calls `initializeDeposits`.
- **Token movements:** caller → cToken, 77,777 units of underlying (`BaseCToken.sol:L1122`). The shares go to the zero address.

## Flow 12: zapper swaps
- **Trigger:** `swapAndDeposit`, `swapAndRepay`, `redeemAndSwap`, `redeemSwapAndDeposit` (`SimpleZapper.sol:L58-L233`)
- **Token movements:** user → zapper → swap venue → cToken or user.
- **Note:** the deployed zappers are unverified and match no tested commit. This flow comes from source code that may differ.

## Function → flow index
| Function | Flow(s) | Caller | Source |
|---|---|---|---|
| `deposit`, `mint` | 1 | Anyone | `BaseCToken.sol:L534` |
| `depositAsCollateral` | 1, 7 | Receiver or position manager | `BaseCToken.sol:L233` |
| `borrow` | 2 | Anyone | `BorrowableCToken.sol:L166` |
| `repay`, `repayFor` | 3, 8 | Anyone | `BorrowableCToken.sol:L282` |
| `withdraw`, `redeem` | 4 | Owner or allowance | `BaseCToken.sol:L562` |
| `redeemFor`, `redeemCollateralFor` | 4 | Delegate | `BaseCToken.sol:L595` |
| `transfer`, `transferFrom` | Shares only | Owner or allowance | `BaseCToken.sol:L609` |
| `liquidate`, `liquidateExact` | 5 | Anyone | `BorrowableCToken.sol:L333` |
| `seize` | 5 | Listed cToken | `BaseCToken.sol:L383` |
| `flashLoan` | 6 | Anyone | `BorrowableCToken.sol:L359` |
| `leverage`, `deleverage` | 7, 8 | Anyone, for itself | `BasePositionManager.sol:L247` |
| `skim` | 10 | DAO | `BorrowableCToken.sol:L426` |
