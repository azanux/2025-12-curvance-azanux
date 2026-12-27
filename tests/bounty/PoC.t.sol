// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { Test, console2 } from "forge-std/Test.sol";
import { BorrowableCToken } from "contracts/market/token/BorrowableCToken.sol";
import { MarketManagerIsolated } from "contracts/market/isolated/MarketManagerIsolated.sol";
import { IERC20 } from "contracts/interfaces/IERC20.sol";

/// Point de depart pour un PoC sur le marche wsrUSD/AUSD, sur un fork de Monad.
/// Copier ce fichier, puis ecrire l'attaque dans test_poc().
contract PoC is Test {
    MarketManagerIsolated constant MM = MarketManagerIsolated(0x627a15859d09C1550e2934991AA95aFc6896e3Ef);
    BorrowableCToken constant C_WSRUSD = BorrowableCToken(0x251B67Ae7e90fDc6a7B080Ee601913A8B2746A28);
    BorrowableCToken constant C_AUSD = BorrowableCToken(0x88e0994E8130EF72bf614CBBcF722839B167c8d1);

    address attacker = makeAddr("attacker");
    IERC20 wsrUSD;
    IERC20 ausd;

    function setUp() public {
        vm.createSelectFork(vm.envOr("MONAD_RPC_URL", string("https://rpc.monad.xyz")));
        wsrUSD = IERC20(C_WSRUSD.asset());
        ausd = IERC20(C_AUSD.asset());
    }

    function test_poc() public {
        deal(address(wsrUSD), attacker, 1_000e18);

        vm.startPrank(attacker);
        wsrUSD.approve(address(C_WSRUSD), type(uint256).max);
        C_WSRUSD.depositAsCollateral(1_000e18, attacker);
        C_AUSD.borrow(500e6, attacker);
        vm.stopPrank();

        // >>> Ecrire l'attaque ici, puis verifier le gain ou la perte avec des assert.

        console2.log("AUSD attaquant (1e6):", ausd.balanceOf(attacker));
        assertEq(ausd.balanceOf(attacker), 500e6);
        assertTrue(MM.isListed(address(C_AUSD)));
    }
}
