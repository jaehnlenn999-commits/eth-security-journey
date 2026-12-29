// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "../src/IERC20.sol";
import {Test} from "forge-std/Test.sol";
import {FalseToken} from "../src/FalseToken.sol";
import {NaiveVault} from "../src/NaiveVault.sol";
import {SecureVault} from "../src/SecureVault.sol";

contract NaiveVaultTest is Test {
    FalseToken token;
    NaiveVault naiveVault;
    SecureVault secureVault;

    address user = makeAddr("Alice");

    uint256 constant DEPOSIT_AMOUNT = 100 ether;

    function setUp() public {
        token = new FalseToken();

        naiveVault = new NaiveVault(IERC20(address(token)));

        secureVault = new SecureVault(IERC20(address(token)));
    }

    // Demonstrates the vulnerability.
    function test_NaiveVaultAcceptsFailedTransfer() public {
        vm.prank(user);
        naiveVault.deposit(DEPOSIT_AMOUNT);

        // Vault incorrectly credits Alice.
        assertEq(naiveVault.balances(user), DEPOSIT_AMOUNT);

        // But the vault received absolutely nothing.
        assertEq(token.balanceOf(address(naiveVault)), 0);
    }

    // Demonstrates the fix.
    function test_SecureVaultRejectsFailedTransfer() public {
        vm.expectRevert(bytes("transfer failed"));

        vm.prank(user);
        secureVault.deposit(DEPOSIT_AMOUNT);

        // No internal balance was credited.
        assertEq(secureVault.balances(user), 0);

        // No tokens entered the vault.
        assertEq(token.balanceOf(address(secureVault)), 0);
    }
}
