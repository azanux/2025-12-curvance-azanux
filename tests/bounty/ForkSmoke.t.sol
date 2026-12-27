// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.28;

import {Test, console2} from "lib/forge-std/src/Test.sol";

interface IERC20Like {
    function balanceOf(address) external view returns (uint256);
    function approve(address, uint256) external returns (bool);
}

interface ICTokenLike {
    function asset() external view returns (address);
    function totalAssets() external view returns (uint256);
    function balanceOf(address) external view returns (uint256);
    function marketOutstandingDebt() external view returns (uint256);
    function debtBalanceUpdated(address) external returns (uint256);
    function depositAsCollateral(uint256, address) external returns (uint256);
    function deposit(uint256, address) external returns (uint256);
    function redeem(uint256, address, address) external returns (uint256);
    function redeemCollateral(uint256, address, address) external returns (uint256);
    function borrow(uint256, address) external;
    function repay(uint256) external;
    function liquidate(address[] calldata, address) external;
    function flashLoan(uint256, bytes calldata) external;
    function flashFee(uint256) external view returns (uint256);
    function setInterestFee(uint256) external;
    function skim() external;
}

interface IAdaptorLike {
    function assetConfig(address, bool) external view returns (bool, address, uint8, uint24);
}
interface IFeedLike {
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80);
}
interface IOracleLike { function getPricingAdaptors(address) external view returns (address[] memory); }
interface IRegistryLike { function oracleManager() external view returns (address); }
interface IManagerLike {
    function setMintPaused(address, bool) external;
    function addPositionManager(address) external;
}

/// Bounty smoke test on a local fork of Monad mainnet. Run:
/// FOUNDRY_PROFILE=bounty MONAD_RPC_URL=https://rpc.monad.xyz forge test -vv
contract ForkSmokeTest is Test {
    address constant REGISTRY = 0x1310f352f1389969Ece6741671c4B919523912fF;
    address constant LISTED_ORACLE = 0x32faD39e79FAc67f80d1C86CbD1598043e52CDb6;
    address constant ACTIVE_ORACLE = 0x65ADF8aE8420A58278De066593E6fF1713A137c5;
    address constant MM = 0x627a15859d09C1550e2934991AA95aFc6896e3Ef;
    ICTokenLike constant C_WSRUSD = ICTokenLike(0x251B67Ae7e90fDc6a7B080Ee601913A8B2746A28);
    ICTokenLike constant C_AUSD = ICTokenLike(0x88e0994E8130EF72bf614CBBcF722839B167c8d1);

    IERC20Like wsr;
    IERC20Like ausd;
    address user = makeAddr("bounty-user");

    function setUp() public {
        vm.createSelectFork(vm.envOr("MONAD_RPC_URL", string("https://rpc.monad.xyz")));
        wsr = IERC20Like(C_WSRUSD.asset());
        ausd = IERC20Like(C_AUSD.asset());
    }

    function _open(uint256 coll, uint256 debt) internal {
        deal(address(wsr), user, coll);
        vm.startPrank(user);
        wsr.approve(address(C_WSRUSD), coll);
        C_WSRUSD.depositAsCollateral(coll, user);
        C_AUSD.borrow(debt, user);
        vm.stopPrank();
    }

    /// Feeds do not update on a fork: after vm.warp they look stale (heartbeats are 32 min for wsrUSD
    /// and 62 min for AUSD). This keeps the live answer and refreshes only its timestamp.
    /// Do not use this helper in a real PoC without justifying it.
    function _warpKeepingPrices(uint256 delta) internal {
        address[2] memory assets = [address(wsr), address(ausd)];
        address[2] memory feeds;
        int256[2] memory answers;
        // Read first: composite feeds revert once one of their inner feeds is stale.
        for (uint256 i; i < 2; ++i) {
            address adaptor = IOracleLike(ACTIVE_ORACLE).getPricingAdaptors(assets[i])[0];
            (, feeds[i],,) = IAdaptorLike(adaptor).assetConfig(assets[i], true);
            vm.prank(adaptor); // toll-gated feeds only answer approved readers
            (, answers[i],,,) = IFeedLike(feeds[i]).latestRoundData();
        }
        vm.warp(block.timestamp + delta);
        for (uint256 i; i < 2; ++i) {
            vm.mockCall(
                feeds[i],
                abi.encodeCall(IFeedLike.latestRoundData, ()),
                abi.encode(uint80(1), answers[i], block.timestamp, block.timestamp, uint80(1))
            );
        }
    }

    function test_active_oracle_is_not_the_listed_one() public view {
        assertEq(IRegistryLike(REGISTRY).oracleManager(), ACTIVE_ORACLE);
        assertTrue(ACTIVE_ORACLE != LISTED_ORACLE);
    }

    function test_log_value_at_risk() public view {
        console2.log("cwsrUSD assets (1e18):", C_WSRUSD.totalAssets());
        console2.log("cAUSD assets (1e6):   ", C_AUSD.totalAssets());
        console2.log("cAUSD debt (1e6):     ", C_AUSD.marketOutstandingDebt());
        console2.log("cAUSD cash (1e6):     ", ausd.balanceOf(address(C_AUSD)));
        assertGt(C_WSRUSD.totalAssets(), 0);
    }

    function test_public_deposit_and_borrow() public {
        _open(10_000e18, 1_000e6);
        assertEq(ausd.balanceOf(user), 1_000e6);
        assertGe(C_AUSD.debtBalanceUpdated(user), 1_000e6);
    }

    function test_public_repay_and_withdraw_after_hold_period() public {
        _open(10_000e18, 1_000e6);
        vm.startPrank(user);
        ausd.approve(address(C_AUSD), type(uint256).max);
        vm.expectRevert(); // 20 minute hold period
        C_AUSD.repay(500e6);
        vm.stopPrank();
        _warpKeepingPrices(20 minutes + 1);
        vm.startPrank(user);
        C_AUSD.repay(500e6);
        uint256 shares = C_WSRUSD.balanceOf(user) / 10;
        C_WSRUSD.redeemCollateral(shares, user, user);
        vm.stopPrank();
        assertGt(wsr.balanceOf(user), 0);
    }

    function test_healthy_account_cannot_be_liquidated() public {
        _open(10_000e18, 1_000e6);
        address[] memory a = new address[](1);
        a[0] = user;
        vm.prank(makeAddr("liquidator"));
        vm.expectRevert();
        C_AUSD.liquidate(a, address(C_WSRUSD));
    }

    function onFlashLoan(uint256 assets, uint256 owed, bytes calldata) external returns (bytes32) {
        assertEq(ausd.balanceOf(address(this)), assets + 1_000e6);
        ausd.approve(address(C_AUSD), owed);
        return bytes32(0);
    }

    function test_public_flash_loan() public {
        _open(10_000e18, 1_000e6);
        vm.prank(user);
        (bool ok,) = address(ausd).call(abi.encodeWithSignature("transfer(address,uint256)", address(this), 1_000e6));
        assertTrue(ok);
        C_AUSD.flashLoan(10_000e6, "");
        assertEq(ausd.balanceOf(address(this)), 1_000e6 - C_AUSD.flashFee(10_000e6));
    }

    function test_gated_functions_revert() public {
        vm.startPrank(user);
        vm.expectRevert();
        C_AUSD.setInterestFee(0);
        vm.expectRevert();
        C_AUSD.skim();
        vm.expectRevert();
        IManagerLike(MM).setMintPaused(address(C_AUSD), true);
        vm.expectRevert();
        IManagerLike(MM).addPositionManager(user);
        vm.stopPrank();
    }
}
