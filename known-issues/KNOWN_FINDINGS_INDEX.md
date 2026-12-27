# Index des problèmes déjà signalés

À consulter avant de travailler sur une piste : un problème déjà audité ou reconnu est exclu du programme. Les titres sont extraits automatiquement des PDF de `audits/` ; lire le PDF pour le détail. « Reconnu » : risque accepté sans correction complète (statut relevé seulement chez TrustSec).

## Cantina 1 2025.4.16

80 titres. Fichier : `audits/Cantina 1 2025.4.16.pdf`

| N° | Titre | Statut |
|---|---|---|
| 3.2.7 |  Malicious users, when given allowance, might drain funds from owners |  |
| 3.2.8 |  Incorrect interface deﬁnition makes contract undeployable |  |
| 3.2.9 | CTokenCompoundingWithExitFee.sol is not EIP-4626 compliant |  |
| 3.2.10 |  Deleveraging position on CTokenCompoundingWithExitFee would always revert |  |
| 3.2.11 |  If a reward token is re-added to GaugePool, a user could drain the contract of it |  |
| 3.2.12 |  Unsold CVE within CurvanceDAOLBP will remain stuck |  |
| 3.2.13 |  Convex Booster functions will revert on Arbitrum because Booster functions on L2 (Arbitrum) have a different interface |  |
| 3.2.14 |  The protocol allows borrowing with small positions in which can result bad debts to protocol |  |
| 3.2.15 |  If protocol leverage fee is set, all calls to deleverage() will revert |  |
| 3.2.16 |  All calls to leverage() will fail if user has suﬃcient preexisting debt |  |
| 3.2.17 |  Miscalculation in claimYieldForGauge() leads to yield manager insolvency |  |
| 3.2.18 |  All claimed gas sent to the DAO if cToken has no pending WETH yield |  |
| 3.2.19 |  Funds will be left in Zapper when performing redeems |  |
| 3.2.20 |  Low value tokens can be reward rate stored incorrectly, losing user yield |  |
| 3.2.21 |  Fee amount sent to one balance manager is more than expected in multiswap() and executeOTC() |  |
| 3.2.22 |  In Convex2PoolCToken.sol and Convex3PoolCToken.sol and Aura CToken, the deposit should not able done when the pool is shut down |  |
| 3.2.23 |  getPricesForAsset() will fail for all MTokens |  |
| 3.2.24 |  User closes and opens a VeCVE lock in the same epoch may result in a loss of points |  |
| 3.2.25 |  VertexInterestRate is derived incorrectly from vertexRatePerYear |  |
| 3.2.26 |  Cross chain emissions rate updates can fail due to insuﬃcient gas |  |
| 3.2.27 |  getLower can return higher value due to ETHUSD conversion assumptions |  |
| 3.2.28 |  Insuﬃcient L2 uptime checks |  |
| 3.2.29 |  Users will lose some funds when unfolding positions with deleverage() |  |
| 3.2.30 |  deleverage() only allows one swap, which isn't suﬃcient for the use case |  |
| 3.2.31 |  Reward distribution fails for all chains if a single chain would receive zero fees |  |
| 3.2.32 |  Harvested Convex rewards cannot be swapped to native tokens due to missing receive function |  |
| 3.2.33 |  CToken yield stops compounding if the reward rate is set to zero |  |
| 3.2.34 |  If the DAO deposits dToken reserves, totalReserves will be miscalculated resulting in an incorrect exchange and borrow rate |  |
| 3.2.35 |  Balancer oracle should not be used while in recovery mode |  |
| 3.2.36 |  Malicious Liquidiy Providers, could artiﬁciously spike Interest rates, to steal value from Borrowes |  |
| 3.2.37 |  GMCToken incorrectly attempts to claim funding fees from GMX |  |
| 3.2.38 |  The averagePrice algorithm will report inaccurate prices in the event of a depeg |  |
| 3.2.39 |  FeeAccumulator.multiSwap may transfer too much CompoundFee |  |
| 3.2.40 |  FeeAccumulator.executeEpochFeeRouter repeats payment of CompoundFee |  |
| 3.2.41 |  Liquidators are not incentivized to socialize bad debt since liquidate is always cheaper than liquidateAccount |  |
| 3.2.42 |  FeeAccumulator.migrateFeeAccumulator did not transfer native token |  |
| 3.2.43 |  Convex2PoolCToken pool info's struct implementaion is completely broken on Arbitrum/Polygon |  |
| 3.2.44 |  CVE bridge will be replayed when chain hard fork |  |
| 3.2.45 |  Utilization ratio Can Be Manipulated Above 100% |  |
| 3.2.46 |  DToken debt can't be repaid/liquidated all due to overﬂow |  |
| 3.2.47 |  DTokens cannot be minted until gaugePool has started |  |
| 3.2.48 |  epochReported is never set in BlastNativeYieldManager |  |
| 3.2.49 |  Users voting power is zero in VeCVE, causing offchain voting failure |  |
| 3.2.50 |  supportsInterface fails to return all supported interfaces in BlastCentralRegistry |  |
| 3.2.51 |  Rewards will be lost when calling setRewardPerSec() more than once for a given epoch |  |
| 3.2.52 |  CVX rewards are not accounted for |  |
| 3.1.1 |  Incorrect Curve LP pricing for 2 pool for non-correlated asset |  |
| 3.1.2 |  CVE token bridging is completely broken and can result in loss of funds if used |  |
| 3.1.3 |  Fee transfers using Wormhole native bridge will be lost forever because PMH doesn't call completeTransferWithPayload |  |
| 3.1.4 |  Fee transfers will be lost when using both CCTP and Wormhole native bridge because assumes USDC address same between chains |  |
| 3.1.5 |  Creation of new locks when number of locks is 0 should update user's claim index to currentEpoch(block.timestamp) + 1 |  |
| 3.1.6 |  Hardcoding the maximise params of gmxReader.getMarketTokenPrice(/*...*/) returns maximum price always |  |
| 3.1.7 |  Due to Bug in processExpiredLock() in VeCVE, users could drain rewards from the CVELocker |  |
| 3.1.8 |  There is no decimal normalization when transferring tokens cross-chain using the TokenBridge.transferTokensWithPayload() |  |
| 3.1.9 |  VertexMultiplierMax is never set, leading to no interest above vertex |  |
| 3.1.10 |  Anyone can call getBorrowRateWithUpdate() to manipulate vertex multiplier |  |
| 3.1.11 |  OCVE option exercise price is squared, leading to overpayment |  |
| 3.1.12 |  VeCVE unlock penalty formula is backwards, providing immediate free unlocks |  |
| 3.1.13 |  Gauge deposits can be temporarily bricked or made insolvent due to unallocated rewards miscalculation |  |
| 3.1.14 |  The userNextClaimIndex will not be increased when userPoints is 0 causing attacker can use expired lock to steal rewards |  |
| 3.1.15 |  chainPoints is never decremented in normal lock expiry, leading to wasted CVE |  |
| 3.1.16 |  _statusOf() overwrite the maxDebt value |  |
| 3.1.17 |  Attacker will claim all past epochs |  |
| 3.1.18 |  DToken transfers are illegitimately restricted if a lender is insolvent |  |
| 3.1.19 |  Wrong underlying price is used when removing collateral |  |
| 3.1.20 |  Early veCVE unlock penalty multiplier is not converted to WAD |  |
| 3.1.21 |  CVELocker.recordEpochRewards is called twice on a recipient chain, preventing reward claiming and stealing rewards |  |
| 3.1.22 |  Posted collateral tokens are transferred without adjusting the user's posted cToken amount |  |
| 3.1.23 |  Collateral tokens that have not been posted in the market may not be able to be transferred due to the liquidity check |  |
| 3.1.24 |  Wrong decimal scalation will result in severe miscalculation of amounts |  |
| 3.1.25 |  Missing RateProvider normalization ensures inaccurate pricing of BalancerStablePool |  |
| 3.1.26 |  The CCTP receiver cannot call MessageTransmitter.receiveMessage causing can not to receive the USDC from the remote chain |  |
| 3.1.27 |  Pending yield not cleared after claiming |  |
| 3.1.28 |  Improper Setting of rewardsPerCVE in ProtocolMessagingHub::receiveWormholeMessages |  |
| 3.2.1 |  Cannot swap and lock rewards into veCVE due to nonReentrant modiﬁer |  |
| 3.2.2 |  Possible for $800 USDC precision loss in FeeAccumulator |  |
| 3.2.3 | Curve2Pool asset pricing is manipulatable, even with reentrancy checks |  |
| 3.2.4 |  No slippage control for harvest function (when compounding back to the LP) in AerodromeStableCToken.sol & volatile |  |
| 3.2.5 |  Excess ETH when BorrowZapper.sol#borrowAndBridge() function is called not refunded |  |
| 3.2.6 |  GMX callback contract does not handle deposit cancelation |  |

## Trail of Bits 1 - 2025.5.23

17 titres. Fichier : `audits/Trail of Bits 1 - 2025.5.23.pdf`

| N° | Titre | Statut |
|---|---|---|
| 1 | GaugeManager’s main pool-related functionalities can be temporarily made to revert |  |
| 2 | Protocol fee calculation rounds down |  |
| 3 | Harvest functionality could lock rewards if the Gelato bot executes an incorrect swap |  |
| 4 | Protocol fee can interfere with the slippage check, resulting in a denial of service |  |
| 5 | Missing validation of Velodrome pool type |  |
| 6 | Debt repayment calculation does not consider fee-on-transfer tokens |  |
| 7 | Contracts do not implement the corresponding interface |  |
| 8 | Redstone oracle unique signers threshold is low |  |
| 9 | Amount of LP tokens received when adding liquidity to Velodrome is not checked |  |
| 10 | rescueToken can be used to transfer double entrypoint tokens |  |
| 11 | removeSigner uses an incorrect index with the authorisedSigners array |  |
| 12 | removeSigner could remove an incorrect signer |  |
| 13 | removeSigner does not update _isAuthorisedSigner for the last signer when moved |  |
| 14 | removeSigner could inadvertently cause a denial of service to the oracle when decrementSignerThreshold is false |  |
| 15 | Unsafe casts in RedstoneCoreAdaptor could prevent the contract from working |  |
| 16 | RedstoneCoreAdaptor’s constructor does not check for duplicate signers |  |
| 17 | Lack of proper error handling |  |

## Sherlock Audit - 2025.9.29

36 titres. Fichier : `audits/Sherlock Audit - 2025.9.29.pdf`

| N° | Titre | Statut |
|---|---|---|
| H-1 | Protocol will become an exit liquidity venue when the price drops below the Price Guard's minimum price [RESOLVED] |  |
| H-2 | Duplicated accounts during liquidation causing the user's entire debt to be liquidated [RESOLVED] |  |
| H-3 | Liquidators can selectively use a price that is more beneficial to themselves at the expense of the users [RESOLVED] |  |
| H-4 | Debt can be reduced without repaying the full amount by taking advantage of the rounding direction [RESOLVED] |  |
| H-5 | BaseCToken::_checkTransfer does not check for correct owner. [RESOLVED] |  |
| H-6 | Incorrect oracle price used for user's first borrow. [RESOLVED] |  |
| H-7 | Exact liquidations allow attackers to drain the protocol [RESOLVED] |  |
| H-8 | Liquidating debt token should accrue interest on collateral token first. [RESOLVED] |  |
| M-1 | Double accounting of new debt when leveraging [RESOLVED] |  |
| M-2 | Previous outstanding debt is used to calculate the new borrowing rate [RESOLVED] |  |
| M-3 | Incorrect price returned from aggregator if the underlying asset's decimals != vault's decimals [RESOLVED] |  |
| M-4 | Debt can be reduced to less than MIN_ACTIVE_LOAN_SIZE making it unprofitable to be liquidated [RESOLVED] |  |
| M-5 | User cannot flip markets due to rounding issue in LiquidityManagerIsolate d.sol::_hypotheticalLiquidityOf. [RESOLVED] |  |
| M-6 | Any random user can frontrun the atlas liquidation and skew the solver orders. [RESOLVED] |  |
| M-7 | timelock.updateRoles() should be called after transferring EC in CentralRegistry. [RESOLVED] |  |
| M-8 | The slippage check in BasePosii tonManager::depositAndLeverage does not work. [RESOLVED] |  |
| M-9 | Accrue interest before updating dynamic IRM params. [RESOLVED] |  |
| L-1 | Hypothetical liquidity is not accounting the outstanding interest [RESOLVED] |  |
| L-2 | pendingRevenue silent overflow [RESOLVED] |  |
| L-3 | OracleManager.sol::notifyFeed Removal() may revert, causing adaptors unable to remove assets. [RESOLVED] |  |
| L-4 | Interest accrual is missing in token transfers [RESOLVED] |  |
| L-5 | Approval is incorrectly removed in onBorrow [RESOLVED] |  |
| L-6 | Tokens with non-string name can't be configured [RESOLVED] |  |
| L-7 | Excess funds are returned to an incorrect address [RESOLVED] |  |
| L-8 | Incorrect permission removal when transferring EC and timelock in CentralRegistry. [RESOLVED] |  |
| L-9 | DAOTimelock should handle the case where old EC is new DAO. [RESOLVED] |  |
| L-10 | User can drain funds in zapper. [RESOLVED] |  |
| L-11 | Allowing _MAXIMUM_VERTEX_MULT IPLIER_MAX = uint96.max is too high. [RESOLVED] |  |
| L-12 | Chainlink sequencer is always checked in OracleManager, even for non chainlink adaptors. [RESOLVED] |  |
| L-13 | Liquidation may revert if bad debt is larger than _totalAssets. [RESOLVED] |  |
| L-14 | BaseZapper and BasePositionManager don't support repaying full debt by setting repayAssets == 0. [RESOLVED] |  |
| L-15 | OracleManager defaults cToke ns[token] to address(0), which is used for native ETH oracles. [RESOLVED] |  |
| L-16 | Dead shares should mint to address(0) instead of cToken. [RESOLVED] |  |
| L-17 | BasePositionManager::depositA ndLeverage should use cToken.depositAsCo llateral for simplicity. [RESOLVED] |  |
| L-18 | Redundant code and documentation errors. [RESOLVED] |  |
| L-19 | BasePositionManager doesn't check cToken/borrowableCToken for leverage/delever age actions, allowing users to take over control during transaction. [RESOLVED] |  |

## TrustSec Audit 1 - 2025.10.17

114 titres. Fichier : `audits/TrustSec Audit 1 - 2025.10.17.pdf`

| N° | Titre | Statut |
|---|---|---|
| H-1 | Oracle deviation thresholds are not accounted for |  |
| H-2 | Duplicate accounts in liquidation allow to liquidate beyond closeFactor |  |
| H-3 | Unsafe Redstone default heartbeat |  |
| H-4 | Stale interest accrual enables bad debt creation and incorrect liquidations |  |
| H-5 | Liquidating healthy account with unhealthy account allows to remove all debts |  |
| H-6 | The _checkTransfer() function uses wrong account for transferFrom() |  |
| H-7 | The isCollateral flag is true on first borrows which leads to mispricing in OracleManager |  |
| H-8 | Min/max price guards override oracle prices leading to bad debt and protocol insolvency |  |
| H-9 | Liquidation rounding allows debt manipulation and breaks market debt invariant |  |
| M-1 | The redeemPaused flag only applies to collateral removals |  |
| M-2 | Native token address inconsistency causes incorrect token equality checks |  |
| M-3 | Accumulated debt rounding creates unrecoverable protocol value |  |
| M-4 | Heartbeat grace period of 60 seconds is too short |  |
| M-5 | Missing interest rate accrual before interest rate parameter update |  |
| M-6 | Changing collateral into borrow position is not possible due to 1 wei rounding difference |  |
| M-7 | VaultAggregator doesn’t support decimal offset |  |
| M-8 | DynamicIRM doesn’t cap the vertexMultiplier when vertexMultiplierMax is updated |  |
| M-9 | Base reserve is ignored in the interest rate calculation |  |
| M-10 | BasePositionManager.onRedeem() doesn’t support swapping through native assets |  |
| M-11 | Multiplying two token amounts should use full precision |  |
| M-12 | Single feed is more permissive than dual-feed | Reconnu |
| M-13 | The transferEmergencyCouncil() and transferTimelockPermissions() functions don’t update the roles in DAOTimelock |  |
| M-14 | Missing accountPositions cleanup after liquidation can cause DoS | Reconnu |
| M-15 | Rounding of marketDebtIndex breaks invariant |  |
| M-16 | Memory corruption in Bytes32Helper can return wrong oracle prices |  |
| M-17 | Debt repayment can be griefed in BasePositionManager and BaseZapper |  |
| M-18 | Interest rate manipulation via uncollateralized deposits and withdrawals | Reconnu |
| M-19 | Borrowers may not experience delayed multiplier and interest rate updates | Reconnu |
| M-20 | Effective adjustment periods are not 10 minutes and accrual paths behave differently | Reconnu |
| M-21 | Borrows below MIN_ACTIVE_LOAN_SIZE are possible due to repayments and exact liquidations |  |
| M-22 | RedStoneCoreAdaptor.addAsset() cannot handle native tokens |  |
| M-23 | Zappers lack validation to prevent callbacks | Reconnu |
| M-24 | Non-atomic IRM upgrade can deny access to the protocol | Reconnu |
| M-25 | Limited interest rate precision can cause significant rounding errors |  |
| M-26 | Transient liquidation configuration is not enforced to be used in isolation | Reconnu |
| M-27 | AuctionManager does not support dynamic close factor |  |
| M-28 | AuctionManager should deny oracles and selectors by default |  |
| M-29 | AuctionManager.setAtlasCloseFactor() as a governor protected function is incompatible with requirements |  |
| M-30 | ERC4337 transactions can be denied due to callbacks, leading to DOS of the protocol | Reconnu |
| L-1 | CTokens breaks ERC4626 standard | Reconnu |
| L-2 | BaseCToken transfers are not compatible with ERC20 | Reconnu |
| L-3 | OracleManager and downstream contracts revert instead of returning error codes | Reconnu |
| L-4 | BaseCToken.supportInterface() breaks EIP165 |  |
| L-5 | DAO retains market permissions during timelock / emergency council transfer |  |
| L-6 | DAO can transfer rounding protection shares from BaseCToken |  |
| L-7 | The rescueToken() safety hatch can’t be overridden to account for external vault shares |  |
| L-8 | BasePositionManager.maxRemainingLeverage() is too restrictive to max out debt |  |
| L-9 | BorrowableCToken miscalculates new debt in borrowForPositionManager() |  |
| L-10 | RedstoneCoreAdaptor price guard must be applied when the price is read |  |
| L-11 | ActionRegistry cooldown can be bypassed through borrow operations | Reconnu |
| L-12 | Market permissions are lost when address becomes EmergencyCouncil or Timelock | Reconnu |
| L-13 | Sanity check in depositAndLeverage() allows excessive slippage |  |
| L-14 | Donated assets can cause totalAssets to underflow on bad debt realization |  |
| L-15 | DAOTimelock doesn’t consider overlap in Emergency Council and DAO address |  |
| L-16 | Bad debt can’t be realized when the collateral token becomes worthless |  |
| L-17 | Removing asset from adapter can revert if not configured as data feed |  |
| L-18 | VaultZapper leaks malicious approval |  |
| L-19 | BaseOracleAdaptor.removeAsset() does not clear price guards |  |
| L-20 | AuctionManager verifies oracles and selectors separately |  |
| L-21 | AuctionManager checkMetacallGasLimit=false setting introduces griefing risk | Reconnu |
| R-1 | Heartbeat grace period is not applied to custom heartbeat values |  |
| R-2 | In Zapper Interface, expectedShares can be ineffective and is not applied consistently |  |
| R-3 | Collateral can be withdrawn with regular allowance |  |
| R-4 | Flashloans enabled on uninitialized markets allow exchange rate manipulation |  |
| R-5 | Slippage check prevents deleveraging for accounts in bad debt |  |
| R-6 | Fee validation is bypassed when swap validation returns early |  |
| R-7 | Inconsistent use of _getTotalAssets() |  |
| R-8 | OracleManager doesn’t round according to getLower |  |
| R-9 | Redstone Core Adaptor allows zero prices when price guard is enabled |  |
| R-10 | AuctionManager ETH transfer reentrancy |  |
| R-11 | DAOTimelock duplicated code |  |
| R-12 | BaseZapper should inherit Multicall |  |
| R-13 | Misleading naming of delegation check |  |
| R-14 | VaultAggregator should cast to ERC4626 Interface |  |
| R-15 | Price guard configuration sanity checks |  |
| R-16 | Inconsistent use of fullMulDiv() in BaseOracleAdaptor |  |
| R-17 | Vault aggregators are incompatible with RedstoneClassicAdaptor |  |
| R-18 | VaultZapper and NativeVaultZapper don’t override redeemSwapAndDeposit() |  |
| R-19 | MAX_LIQUIDATION_INCENTIVE should be applied to liqIncHard |  |
| R-20 | Insufficient range for minPrice in BaseOracleAdaptor |  |
| R-21 | Auction buffer unexpectedly applies to cHard |  |
| R-22 | Approval not correctly reset in BasePositionManager |  |
| R-23 | Chain removal should be protected by elevated permissions |  |
| R-24 | Validation improvements |  |
| R-25 | Redundant liquidation pause flags in MarketManagerIsolated |  |
| R-26 | Set _useVirtualShares() to false |  |
| R-27 | Incomplete price validation in token configuration checks |  |
| R-28 | RedstoneCoreAdaptor.getPrice() should return price even if error is true |  |
| R-29 | SwapperLib should round up slippage |  |
| R-30 | SwapperLib underestimates outAmount when inputToken equals outputToken |  |
| R-31 | Unnecessary swap action required when debtAsset equals collateralAsset |  |
| R-32 | Document that slippage check in BasePositionManager is sanity check, not security guarantee |  |
| R-33 | Cooldown reduction side effects should be documented |  |
| R-34 | Unnecessary WAD multiplication and division in leverage calculation |  |
| R-35 | Unify protocol interest fee config |  |
| R-36 | Inconsistent msg.value validation and unnecessary receive() in BaseZapper |  |
| R-37 | Dead code for swapPermit2 in OdosCalldataChecker |  |
| R-38 | Introduce lower max for multiplier |  |
| R-39 | Insufficient precision in DynamicIRM threshold derivation |  |
| R-40 | LiquidityManagerIsolated _collateralValue() should round like _assetValue() |  |
| R-41 | BasePositionManager leverage() and deleverage() should check cToken is listed before interaction |  |
| R-42 | MAX_DEBT_CAP is inconsistent with uint136 totalSupply assumption |  |
| R-43 | Use custom error instead of underflow revert when removing too much collateral |  |
| R-44 | Inconsistent rounding in protocol fee share calculation |  |
| R-45 | OracleManager should not be called with address(0) asset |  |
| R-46 | BaseCToken should support flashLoan() as a source of revenue |  |
| R-47 | Redundant overflow check for revenue accumulation in AuctionManager |  |
| R-48 | CentralRegistry should support locking markets |  |
| R-49 | AuctionManager UserOp can call unintended functions |  |
| R-50 | AuctionManager destination setters should distribute revenue |  |
| R-51 | SwapUnsafe() in Zappers |  |
| R-52 | Redundant code |  |
| R-53 | Coding style improvements |  |
| R-54 | Documentation errors |  |

## TrustSec Audit 2 - 2025.11.22

14 titres. Fichier : `audits/TrustSec Audit 2 - 2025.11.22.pdf`

| N° | Titre | Statut |
|---|---|---|
| M-1 | Rounding up of user debt leads to bad debt realization beyond vested assets | Reconnu |
| L-1 | OracleManager functions can break zero price invariant due to exchange rate conversion |  |
| L-2 | LiquidityManagerIsolated._hypotheticalLiquidityOf() fails to check error code for debt token price |  |
| R-1 | AuctionManager incorrectly documents requireFulfillment flag |  |
| R-2 | MIN_LOAN_SIZE is checked incorrectly when there is more than one debt token |  |
| R-3 | Reentrancy guard modifier should be executed before other modifiers |  |
| R-4 | BorrowableCToken.flashLoan() uses ineffective assetsHeld() check |  |
| R-5 | Derivation of MIN_LIQUIDATION_BUFFER is inconsistent |  |
| R-6 | Documentation errors |  |
| R-7 | Redundant code |  |
| R-8 | Missing access controls for non-view functions |  |
| R-9 | MarketManagerIsolated.updateTokenConfig() fails to check closeFactorMin |  |
| R-10 | Rounding up user debts can cause debtCap to be exceeded |  |
| R-11 | StaticPriceAggregator.getRoundData() should match Chainlink feeds |  |

## Trail of Bits Invariant Development 1 - 2024.3.13

13 titres. Fichier : `audits/Trail of Bits Invariant Development 1 - 2024.3.13.pdf`

| N° | Titre | Statut |
|---|---|---|
| 1 | Combining continuous locks into single continuous lock terminal results in 1 wei in profit |  |
| 2 | Combining some noncontinuous locks into single continuous lock terminal does not change userPoints |  |
| 3 | Calls to repay with excessive amount result in underflow and panic |  |
| 4 | processExpiredLock called with the relock option does not delete the existing lock |  |
| 5 | Combining locks is still possible after the system is shut down |  |
| 6 | combineAllLocks erroneously decreases user points when used with expired lock |  |
| 7 | repayWithBadDebt can be 1 wei off and cause a panic |  |
| 8 | Possible underflow in combineAllLocks due to 1-wad difference in veCVE balance and user points |  |
| 9 | Negative prices from OracleRouter cause underflow and panic |  |
| 10 | Division-by-zero error in _canLiquidate results in a panic |  |
| 11 | Missing validation allows the DAO address to be liquidated |  |
| 12 | Missing validation allows the DAO address to be the liquidator |  |
| 13 | The repay function will panic if a user’s total borrows and debt balance are 1 wei off |  |

## GitHub

4 issues et 340 pull requests dans `github-issues/ISSUES_ET_PRS.md`. À lire en priorité : #335 (corrections d'audit de Protocol Manager), #331, #328 et #326.
