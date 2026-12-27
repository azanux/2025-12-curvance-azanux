// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { Test, console2 } from "forge-std/Test.sol";
import { BorrowableCToken } from "contracts/market/token/BorrowableCToken.sol";
import { IERC20 } from "contracts/interfaces/IERC20.sol";

interface IOracleLike { function getPricingAdaptors(address) external view returns (address[] memory); }
interface IAdaptorLike { function assetConfig(address, bool) external view returns (bool, address, uint8, uint24); }

/// Remplace le flux de prix sur le fork : prix reel fige, date toujours fraiche.
/// Sans cela, chaque vm.warp rend le prix perime et bloque les emprunts.
contract FrozenFeed {
    int256 public answer;
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80) {
        return (1, answer, block.timestamp, block.timestamp, 1);
    }
}

/// Actions que le fuzzer peut appeler, avec des montants realistes.
contract Handler is Test {
    BorrowableCToken immutable cColl;
    BorrowableCToken immutable cDebt;
    IERC20 immutable coll;
    IERC20 immutable debt;
    address[] public actors;
    mapping(bytes32 => uint256) public ok;

    /// Une action qui echoue laisse son prank actif et fausse la suivante : on repart propre.
    modifier clean() {
        vm.stopPrank();
        _;
    }

    constructor(BorrowableCToken c, BorrowableCToken d) {
        (cColl, cDebt) = (c, d);
        (coll, debt) = (IERC20(c.asset()), IERC20(d.asset()));
        for (uint256 i; i < 3; ++i) actors.push(makeAddr(string.concat("actor", vm.toString(i))));
    }

    function depositCollateral(uint256 who, uint256 amount) external clean {
        address a = actors[who % 3];
        amount = bound(amount, 1e18, 10_000e18);
        coll.transfer(a, amount);
        vm.startPrank(a);
        coll.approve(address(cColl), amount);
        cColl.depositAsCollateral(amount, a);
        vm.stopPrank();
        ok["deposit"]++;
    }

    function borrow(uint256 who, uint256 amount) external clean {
        address a = actors[who % 3];
        amount = bound(amount, 11e6, 5_000e6);
        vm.prank(a);
        cDebt.borrow(amount, a);
        ok["borrow"]++;
    }

    function repay(uint256 who) external clean {
        address a = actors[who % 3];
        uint256 owed = cDebt.debtBalanceUpdated(a);
        if (owed == 0) return;
        uint256 held = debt.balanceOf(a);
        if (held < owed) debt.transfer(a, owed - held);
        vm.startPrank(a);
        debt.approve(address(cDebt), owed);
        cDebt.repay(0);
        vm.stopPrank();
        ok["repay"]++;
    }

    function redeemCollateral(uint256 who, uint256 shares) external clean {
        address a = actors[who % 3];
        uint256 posted = cColl.collateralPosted(a);
        if (posted == 0) return;
        shares = bound(shares, 1, posted);
        vm.prank(a);
        cColl.redeemCollateral(shares, a, a);
        ok["redeem"]++;
    }

    function warp(uint256 delta) external clean {
        vm.warp(block.timestamp + bound(delta, 1 minutes, 1 days));
        ok["warp"]++;
    }
}

contract CurvanceInvariant is Test {
    address constant ACTIVE_ORACLE = 0x65ADF8aE8420A58278De066593E6fF1713A137c5;
    BorrowableCToken constant C_WSRUSD = BorrowableCToken(0x251B67Ae7e90fDc6a7B080Ee601913A8B2746A28);
    BorrowableCToken constant C_AUSD = BorrowableCToken(0x88e0994E8130EF72bf614CBBcF722839B167c8d1);
    address constant OTHER_MARKET_CAUSD = 0xD1BFEA1728ffe98F515f26082fACfcc3341691D4;
    Handler handler;

    function setUp() public {
        // MONAD_BLOCK fige le bloc : Forge garde alors l'etat en cache et les relances sont bien plus rapides.
        string memory rpc = vm.envOr("MONAD_RPC_URL", string("https://rpc.monad.xyz"));
        uint256 blockNumber = vm.envOr("MONAD_BLOCK", uint256(0));
        if (blockNumber == 0) vm.createSelectFork(rpc);
        else vm.createSelectFork(rpc, blockNumber);
        _freezePrice(C_WSRUSD.asset());
        _freezePrice(C_AUSD.asset());
        handler = new Handler(C_WSRUSD, C_AUSD);
        targetContract(address(handler));
        // Expediteur fixe : sinon chaque adresse aleatoire declenche des requetes RPC.
        targetSender(address(0xBEEF));
        // Financement unique. deal() echoue sur AUSD (solde compacte dans le stockage) :
        // on prend des AUSD au marche savUSD, qui n'est pas teste ici.
        deal(C_WSRUSD.asset(), address(handler), 5_000_000e18);
        IERC20 ausd = IERC20(C_AUSD.asset());
        vm.prank(OTHER_MARKET_CAUSD);
        ausd.transfer(address(handler), 300_000e6);
    }

    function _freezePrice(address asset) internal {
        address adaptor = IOracleLike(ACTIVE_ORACLE).getPricingAdaptors(asset)[0];
        (, address feed,,) = IAdaptorLike(adaptor).assetConfig(asset, true);
        vm.prank(adaptor);
        (, int256 answer,,,) = FrozenFeed(feed).latestRoundData();
        vm.etch(feed, type(FrozenFeed).runtimeCode);
        vm.store(feed, bytes32(0), bytes32(uint256(answer)));
    }

    /// Controle : chaque action du handler peut reussir.
    function test_handler_actions_work() public {
        handler.depositCollateral(0, 1_000e18);
        handler.borrow(0, 500e6);
        handler.warp(1 hours);
        handler.repay(0);
        handler.redeemCollateral(0, type(uint256).max);
        assertEq(handler.ok("repay"), 1);
        assertEq(handler.ok("redeem"), 1);
        assertEq(C_AUSD.debtBalance(handler.actors(0)), 0);
    }

    /// Collateral declare <= parts reellement detenues.
    /// forge-config: bounty.invariant.runs = 32
    /// forge-config: bounty.invariant.depth = 60
    /// forge-config: bounty.invariant.fail-on-revert = false
    function invariant_collateral_backed_by_shares() public view {
        for (uint256 i; i < 3; ++i) {
            address a = handler.actors(i);
            assertLe(C_WSRUSD.collateralPosted(a), C_WSRUSD.balanceOf(a));
        }
    }

    function afterInvariant() public view {
        console2.log("deposit/borrow", handler.ok("deposit"), handler.ok("borrow"));
        console2.log("repay/redeem", handler.ok("repay"), handler.ok("redeem"));
    }
}
