# 5. Contracts reference

State-changing external and public functions, generated from the source. "Access" lists the permission checks found in the function body; "see code" means the check is an inline condition. Deployed addresses are in `../deployed/INDEX.csv`.

## `BaseCToken`

- **Purpose:** ERC-4626 share token. Holds the underlying asset and the posted-collateral ledger.
- **Source:** `curvance-111fa4f8e/contracts/market/token/BaseCToken.sol`
- **Inherits:** ERC4626, PluginDelegable, ReentrancyGuard, Multicall, ERC165

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `initializeDeposits` | MarketManager | no | Enables a token's functionality inside a market, executed via marketManager | L170 |
| `withdrawByPositionManager` | position manager | yes | Used by a Position Manager contract to redeem assets from collateralized shares by `account` to perform a complex action | L196 |
| `depositAsCollateral` | receiver itself or position manager | yes | Caller deposits `assets` into the market, `receiver` receives shares, and collateralization of `assets` is enabled | L233 |
| `depositAsCollateralFor` | delegate | yes | Caller deposits `assets` into the market, `receiver` receives shares, and collateralization of `assets` is enabled | L262 |
| `withdrawCollateral` | owner or ERC-20 allowance | yes | Caller withdraws assets from the market and burns their shares | L282 |
| `redeemCollateral` | owner or ERC-20 allowance | yes | Caller withdraws assets from the market and burns their shares | L296 |
| `redeemCollateralFor` | delegate | yes | Caller withdraws assets from the market and burns their shares, on behalf of `owner` | L313 |
| `postCollateral` | anyone | no | Posts `shares` as collateral inside this market | L325 |
| `postCollateralFor` | delegate | no | Posts `shares` as collateral inside this market for `account` | L338 |
| `removeCollateral` | anyone | no | Removes `shares` of collateral posted inside this market | L351 |
| `removeCollateralFor` | delegate | no | Removes `shares` of collateral posted inside this market for `account` | L363 |
| `seize` | listed cToken of the same market | yes | Transfers collateralized cToken shares from `accounts` to `liquidator` as part of a liquidation | L383 |
| `exchangeRateUpdated` | anyone | no | Updates pending assets and returns the up-to-date exchange rate from the underlying to the BorrowableCToken | L433 |
| `getSnapshotUpdated` | anyone | no | Updates pending assets and returns a snapshot of the cToken and `account` data | L451 |
| `deposit` | anyone | yes | Caller deposits `assets` into the market and `receiver` receives shares | L534 |
| `mint` | anyone | yes | Caller deposits `shares` into the market and `receiver` receives shares | L548 |
| `withdraw` | owner or ERC-20 allowance | yes | Withdraws `assets` from the market, and burns `owner` shares | L562 |
| `redeem` | owner or ERC-20 allowance | yes | Withdraws assets, quoted in `shares` from the market, and burns `owner` shares | L578 |
| `redeemFor` | delegate | yes | Withdraws assets, quoted in `shares` from the market, and burns `owner` shares, sending assets to `receiver` | L595 |
| `transfer` | anyone | yes | Transfers `amount` tokens from caller to `to` | L609 |
| `transferFrom` | ERC-20 allowance | yes | Transfers `amount` tokens from `owner` to `receiver` | L628 |
| `accrueIfNeeded` | anyone | no | Can accrue pending yield, configure next vesting period, and updates vesting data, if needed | L736 |

## `BorrowableCToken`

- **Purpose:** Extends the share token with debt, interest accrual, liquidation and flash loans. All 40 listed cTokens are this contract, including the collateral-only ones, whose `debtCaps` value is 0.
- **Source:** `curvance-111fa4f8e/contracts/market/token/BorrowableCToken.sol`
- **Inherits:** BaseCTokenWithYield

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `setIRM` | Elevated | no | Accrues pending interest and updates the interest rate model (`IRM`) used by this borrowableCToken | L131 |
| `setInterestFee` | Elevated | no | Accrues pending interest and updates the fee that the protocol takes on interest paid by borrowers | L152 |
| `borrow` | anyone | yes | Borrows underlying tokens from lenders, based on collateral posted inside this market by the caller | L166 |
| `borrowFor` | delegate | yes | Used by a delegated user to borrow underlying tokens from lenders, based on collateral posted inside this market by `account` | L194 |
| `borrowForPositionManager` | position manager | yes | Used by a Position Manager contract to borrow assets from lenders, based on collateralized shares by `account` to perform a complex action | L237 |
| `repay` | anyone | yes | Repays outstanding debt to lenders, freeing up their collateral posted inside this market | L282 |
| `repayFor` | anyone | yes | Repays outstanding debt to lenders, on behalf of `owner`, freeing up their collateral posted inside this market | L292 |
| `liquidateExact` | anyone | yes | Liquidates `accounts`' collateral by repaying `amount` debt and transferring the liquidated collateral to the liquidator | L306 |
| `liquidate` | anyone | yes | Liquidates `accounts` for as much collateral as possible by repaying debt and transferring the liquidated collateral to the liquidator | L333 |
| `flashLoan` | anyone | yes | Lends a caller `assets` for a transaction to execute desired programmatic logic, full return of lent assets + a fee by the end of the transaction is required | L359 |
| `marketOutstandingDebtUpdated` | anyone | no | Updates pending interest and then returns the current market-wide outstanding debt | L392 |
| `debtBalanceUpdated` | anyone | no | Updates pending interest and returns the current outstanding debt owed by `account` | L409 |
| `skim` | Dao | yes | Recovers any accumulated excess underlying from rounding or unsolicited donations, to the DAO address | L426 |

## `MarketManagerIsolated`

- **Purpose:** Risk engine of one two-token market. Holds no assets.
- **Source:** `curvance-111fa4f8e/contracts/market/isolated/MarketManagerIsolated.sol`
- **Inherits:** LiquidityManagerIsolated, IMarketManager, ERC165, Multicall

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `statusOf` | anyone | no | Determine `account`'s current status between collateral, debt, and additional liquidity | L324 |
| `canCollateralize` | calling cToken | no | Checks if the account should be allowed to collateralize their shares of the given market | L349 |
| `canRedeemWithCollateralRemoval` | calling cToken | no | Checks if the account should be allowed to redeem tokens in the given market, and then redeems | L406 |
| `canBorrow` | calling cToken | no | Checks if the account should be allowed to borrow the underlying asset of the given market | L439 |
| `canBorrowWithNotify` | calling cToken | no | Checks if the account should be allowed to borrow the underlying asset of the given market, and notifies the market of the borrow | L457 |
| `notifyBorrow` | calling cToken | no | Updates `account` cooldownTimestamp to the current block timestamp | L472 |
| `canLiquidate` | calling cToken | no | Validates and processes batch liquidations for multiple accounts, calculating collateral seizure amounts, debt repayment, and bad debt based on account health and market  | L569 |
| `canTransfer` | calling cToken | no | Checks if the account should be allowed to transfer collateral tokens in the given market | L686 |
| `listTokens` | Market | no | List isolated Curvance token pair to the market and enable deposits | L721 |
| `updateTokenConfig` | Market | no | Sets token liquidity configuration values for `newConfig.cToken` a listed cToken inside this market | L807 |
| `setLiquidationPaused` | Market | no | Admin function to set market-wide liquidation status | L977 |
| `setRedeemPaused` | Market | no | Admin function to set market-wide redemption status | L988 |
| `setTransferPaused` | Market | no | Admin function to set market-wide transfer status | L999 |
| `setMintPaused` | Market | no | Admin function to set token-specific Curvance token minting status | L1012 |
| `setCollateralizationPaused` | Market | no | Admin function to set token-specific Curvance token collateralization status | L1026 |
| `setBorrowPaused` | Market | no | Admin function to set token-specific Curvance token borrowing status | L1040 |
| `addPositionManager` | Market | no | Adds a new position manager address for complex position actions | L1053 |
| `removePositionManager` | Market | no | Removes a current position manager address from complex position actions | L1079 |
| `setTransientLiquidationConfig` | Auction | no | Enables an auction-based liquidation, potentially with a dynamic close factor and liquidation penalty values in transient storage | L1101 |
| `resetTransientLiquidationConfig` | Auction | no | Called from the AuctionManager as a post hook after liquidations are tried to enable all collateral to be liquidated outside an Auction tx | L1165 |

## `DynamicIRM`

- **Purpose:** Interest rate model with a kink (vertex) and a multiplier that moves every 10 minutes.
- **Source:** `curvance-111fa4f8e/contracts/market/DynamicIRM.sol`
- **Inherits:** IDynamicIRM, ERC165

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `setLinkedToken` | Dao, once | no | Sets the dynamic interest rate model's linked borrowable Curvance token (cToken) which interest rates this contract will manage | L271 |
| `updateDynamicIRM` | Market | no | Updates the dynamic interest rate model's configuration for calculating interest payment for `linkedToken` | L319 |
| `adjustedBorrowRate` | linked cToken | no | Calculates the interest rate paid per second by borrowers, in percentage paid, per second, in `WAD`, and updates `vertexMultiplier` if necessary | L358 |

## `OracleManager`

- **Purpose:** Price router. This is the active version, `0x65ADF8aE8420A58278De066593E6fF1713A137c5`.
- **Source:** `curvance-be57efa08-oracle/contracts/oracles/OracleManager.sol`
- **Inherits:** IOracleManager

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `addAssetPricingAdaptor` | Elevated | no | Adds a new dependency for pricing `asset` on `adaptor` | L212 |
| `replaceAssetPricingAdaptor` | Elevated | no | Replaces the dependency on pricing from `adaptorToRemove` for `asset` in favor of adding dependency on pricing to `adaptorToAdd` | L268 |
| `removeAssetPricingAdaptor` | Elevated | no | Removes the dependency on pricing from `adaptor` for `asset` | L316 |
| `notifyFeedRemoval` | approved adaptor | no | Potentially removes the dependency on pricing from `adaptor` for `asset`, triggered by an adaptor's notification of a price feed's removal | L336 |
| `addCTokenSupport` | Elevated | no | Adds a new Curvance token to the Oracle Manager | L375 |
| `replaceApprovedAdaptor` | Elevated | no | Removes adaptor approval for `adaptorToRemove`, then, adds adaptor approval for `adaptorToAdd` | L405 |
| `addApprovedAdaptor` | Elevated | no | Adds `newAdaptor` as an approved adaptor | L427 |
| `removeApprovedAdaptor` | Elevated | no | Removes `adaptorToRemove` as an approved adaptor | L442 |
| `setDeviationBounds` | Elevated | no | Sets new deviation bound values for pricing adaptors that must be exceeded before `CAUTION` or `BAD_SOURCE` error codes are activated for `asset` | L469 |
| `getPriceIsolatedPair` | anyone | no | Retrieves the prices of a collateral token, and debt token underlying | L592 |
| `getPricesForMarket` | anyone | no | Retrieves the prices and account data of multiple assets inside a Curvance Market | L667 |

## `ChainlinkAdaptor`

- **Purpose:** Reads Chainlink-style feeds. Active version: `0x42B318abFDE82a43B3685eB65a5863B9367B22e1`.
- **Source:** `curvance-be57efa08-oracle/contracts/oracles/adaptors/chainlink/ChainlinkAdaptor.sol`
- **Inherits:** BaseOracleAdaptor

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `addAsset` | Elevated | no | Adds pricing support for `asset` via a new Chainlink feed | L68 |

## `BaseOracleAdaptor`

- **Purpose:** Shared price guards and staleness check.
- **Source:** `curvance-be57efa08-oracle/contracts/oracles/adaptors/BaseOracleAdaptor.sol`
- **Inherits:** IOracleAdaptor

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `setGuardedPriceConfig` | Market | no | Sets a PriceGuard when pricing `asset` denominated either USD or native tokens depending on `inUSD` | L112 |
| `disableGuardedPriceConfig` | Market | no | Disables any PriceGuard active when pricing `asset` denominated either USD or native tokens depending on `inUSD` | L203 |
| `removeAsset` | Elevated | no | Removes a supported asset from the adaptor, and any price guard configured | L214 |

## `CentralRegistry`

- **Purpose:** Role registry and protocol-wide addresses.
- **Source:** `curvance-111fa4f8e/contracts/architecture/CentralRegistry.sol`
- **Inherits:** ERC165, ActionRegistry

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `withdrawFees` | Dao | yes | Withdraw fees in `feeToken` from this central registry | L350 |
| `setGenesisEpoch` | Elevated | no | Sets a new genesis epoch | L364 |
| `setFeeToken` | Elevated | no | Sets the fee token address | L387 |
| `setCVE` | Elevated | no | Sets the CVE contract address | L400 |
| `setVeCVE` | Elevated | no | Sets the veCVE contract address | L413 |
| `setRewardManager` | Elevated | no | Sets the Reward Manager contract address | L426 |
| `setGaugeManager` | Elevated | no | Sets the Gauge Manager contract address | L439 |
| `setVotingHub` | Elevated | no | Sets the voting hub contract address | L451 |
| `setMessagingHub` | Elevated | no | Sets the messaging hub contract address | L462 |
| `setOracleManager` | Elevated | no | Sets the Oracle Manager contract address | L473 |
| `setFeeManager` | Elevated | no | Sets the Fee Manager contract address | L484 |
| `setCrosschainCore` | Elevated | no | Sets the Crosschain Core contract address | L495 |
| `setCrosschainRelayer` | Elevated | no | Sets the Crosschain Relayer contract address | L506 |
| `setTokenMessager` | Elevated | no | Sets the Token Messager contract address | L517 |
| `setMessageTransmitter` | Elevated | no | Sets the Message Transmitter contract address | L528 |
| `setDomain` | Elevated | no | Sets the domain | L539 |
| `setProtocolCompoundFee` | Elevated | no | Sets the fee from yield by Curvance DAO to use as gas to compound rewards for users | L553 |
| `setProtocolYieldFee` | Elevated | no | Sets the fee taken by Curvance DAO on all yield generated by the protocol | L575 |
| `setProtocolLeverageFee` | Elevated | no | Sets the fee taken by Curvance DAO on leverage/deleverage via position managers | L597 |
| `setDefaultProtocolInterestFee` | Elevated | no | Sets the fee taken by Curvance DAO on interest generated | L618 |
| `setEarlyUnlockPenaltyMultiplier` | Elevated | no | Sets the early unlock penalty value for when users unlock their veCVE early | L637 |
| `setVoteBoostMultiplier` | Elevated | no | Sets the voting power boost received by locks using Continuous Lock mode | L662 |
| `setLockBoostMultiplier` | Elevated | no | Sets the emissions boost received by choosing to lock emissions in veCVE | L684 |
| `setSlippageLimit` | Elevated | no | Sets the maximum slippage users can input with swap instructions | L705 |
| `setEmissionsAllocatedByEpoch` | votingHub | no | Sets the amount of token rewards allocated on this chain, for an epoch | L727 |
| `setEraTargetEmissions` | Elevated | no | Sets the target token emissions for each Protocol Era | L742 |
| `transferDaoPermissions` | Elevated | no | Transfers DAO permissions to another address | L761 |
| `transferTimelockPermissions` | EmergencyCouncil | no | Transfers Timelock permissions to another address | L801 |
| `transferEmergencyCouncil` | EmergencyCouncil | no | Transfers Emergency Council permissions to another address | L855 |
| `addMarketManager` | Elevated | no | Adds a new Market Manager | L914 |
| `removeMarketManager` | Elevated | no | Removes a current Market Manager from Curvance | L945 |
| `addLockingPermissions` | Elevated | no | Adds an approved address to create locks for other addresses inside Curvance | L988 |
| `removeLockingPermissions` | Elevated | no | Removes an approved address to create locks for other addresses inside Curvance | L1007 |
| `addAuctionPermissions` | Elevated | no | Authorizes an address to manage auction process | L1025 |
| `removeAuctionPermissions` | Elevated | no | Deauthorizes an address to manage auction process | L1043 |
| `addMarketPermissions` | Elevated | no | Authorizes an address to manage markets | L1065 |
| `removeMarketPermissions` | Elevated | no | Deauthorizes an address to manage markets | L1086 |
| `addHarvestPermissions` | Elevated | no | Authorizes an address to manage harvest process | L1104 |
| `removeHarvestPermissions` | Elevated | no | Deauthorizes an address to manage harvest process | L1122 |
| `addChain` | Elevated | no | Adds support for a new chain | L1152 |
| `removeChain` | Elevated | no | Removes support for a chain | L1191 |
| `unlockAuctionForMarket` | Auction | no | Unlocks a market to process auction-based liquidations | L1249 |
| `resetAuctionForMarket` | Auction | no | Relocks a market for auction-based liquidations | L1269 |
| `setExternalCalldataChecker` | Elevated | no | Sets an external calldata checker contract | L1322 |
| `setMulticallChecker` | Elevated | no | Sets a multicall calldata checker contract | L1339 |

## `DAOTimelock`

- **Purpose:** OpenZeppelin timelock with a 5-day minimum delay.
- **Source:** `curvance-111fa4f8e/contracts/architecture/DAOTimelock.sol`
- **Inherits:** TimelockController, ERC165

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `updateRoles` | anyone | no | Permissionlessly update roles if it has been changed through the Protocol Central Registry | L77 |

## `BasePositionManager`

- **Purpose:** One-transaction leverage and deleverage. Base of all position managers.
- **Source:** `curvance-d64b7c5a6-posmgr/contracts/market/position-management/BasePositionManager.sol`
- **Inherits:** IPositionManager, PluginDelegable, ERC165, ReentrancyGuard, Multicall

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `depositAndLeverage` | anyone | yes | Deposits into a Curvance position and then leverages in favor of increasing both collateral and debt inside the system | L216 |
| `leverage` | anyone | yes | Leverages an active Curvance position in favor of increasing both collateral and debt inside the system | L247 |
| `leverageFor` | delegate | yes | Leverages an active Curvance position in favor of increasing both collateral and debt inside the system, via delegation | L279 |
| `deleverage` | anyone | yes | Deleverages an active Curvance position in favor of decreasing both collateral and debt inside the system | L313 |
| `deleverageFor` | delegate | yes | Deleverages an active Curvance position in favor of decreasing both collateral and debt inside the system, via delegation | L344 |
| `onBorrow` | calling cToken | yes | Callback function to execute post borrow of `borrowableCToken`'s asset and swap it to deposit new collateralized shares for `owner` | L376 |
| `onRedeem` | calling cToken | yes | Callback function to execute post redemption of `cToken`'s asset and swap it to repay outstanding debt for `owner` | L457 |

## `SimpleZapper`

- **Purpose:** Swap-and-deposit helper. The deployed zappers are not verified and match no tested commit: treat this source as indicative.
- **Source:** `curvance-d64b7c5a6-posmgr/contracts/plugins/market/SimpleZapper.sol`
- **Inherits:** BaseZapper

| Function | Access | Moves value | Summary | Line |
|---|---|---|---|---|
| `swapAndDeposit` | anyone | yes | Swaps then deposits `swapAction.outputToken`, a cToken asset, and enters into Curvance position, for `receiver` | L58 |
| `swapAndRepay` | anyone | yes | Swaps then repays outstanding debt for `receiver` | L120 |
| `redeemAndSwap` | anyone | yes | Withdraws from a Curvance position, and swaps it into desired token (swapAction.outputToken) | L189 |
| `redeemSwapAndDeposit` | anyone | yes | Withdraws a Curvance position, swaps it into desired token (swapAction.outputToken) and then deposits it into a new position | L233 |
