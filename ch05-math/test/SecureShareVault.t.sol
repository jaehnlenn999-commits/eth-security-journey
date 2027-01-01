// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "../src/IERC20.sol";
import {MockERC20} from "../src/MockERC20.sol";
import {SecureShareVault} from "../src/SecureShareVault.sol";

contract SecureShareVaultTest is Test {
    MockERC20 token;
    SecureShareVault vault;

    address attacker = makeAddr("Attacker");
    address victim = makeAddr("Victim");

    uint256 constant MIN_SHARES = 1000;

    function setUp() public {
        token = new MockERC20();
        vault = new SecureShareVault(IERC20(address(token)));

        token.mint(attacker, 1_002_001);
        token.mint(victim, 1000);

        vm.prank(attacker);
        token.approve(address(vault), type(uint256).max);

        vm.prank(victim);
        token.approve(address(vault), type(uint256).max);
    }

    function test_FirstDepositorSharesAreLocked() public {
        vm.prank(attacker);
        vault.deposit(1001);

        assertEq(vault.shares(address(0)), MIN_SHARES);
        assertEq(vault.shares(attacker), 1);
        assertEq(vault.totalShares(), 1001);
    }

    function test_InflatedExchangeRateRejectsVictimDeposit() public {
        // First depositor establishes the initial shares.
        vm.prank(attacker);
        vault.deposit(1001);

        // Large direct donation manipulates the exchange rate.
        vm.prank(attacker);
        token.transfer(address(vault), 1_001_000);

        // Victim's deposit would mint zero shares.
        vm.expectRevert(bytes("zero shares"));
        vm.prank(victim);
        vault.deposit(1000);

        // Victim's tokens remain untouched.
        assertEq(token.balanceOf(victim), 1000);
        assertEq(vault.shares(victim), 0);

        // Vault's existing assets remain intact.
        assertEq(token.balanceOf(address(vault)), 1_002_001);
    }

    function test_FirstDepositBelowMinimumReverts() public {
        vm.expectRevert(bytes("first deposit too small"));

        vm.prank(attacker);
        vault.deposit(999);
    }
}
