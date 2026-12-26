// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SecureBank} from "../src/SecureBank.sol";
import {ReentrancyAttacker, IBank} from "../src/ReentrancyAttacker.sol";

contract SecureBankTest is Test {
    SecureBank bank;
    address alice;

    function setUp() public {
        bank = new SecureBank();
        alice = makeAddr("alice");

        vm.deal(alice, 1 ether);
    }

    function test_AliceCanWithdraw() public {
        vm.startPrank(alice);

        bank.deposit{value: 1 ether}();

        assertEq(bank.balances(alice), 1 ether);

        bank.withdraw();

        vm.stopPrank();

        assertEq(bank.balances(alice), 0);
        assertEq(alice.balance, 1 ether);
        assertEq(address(bank).balance, 0);
    }

    function testFuzz_DepositWithdraw(uint96 amount) public {
        vm.assume(amount > 0);
        vm.deal(alice, amount);
        vm.startPrank(alice);
        bank.deposit{value: amount}();
        bank.withdraw();
        vm.stopPrank();
        assertEq(alice.balance, amount);
        assertEq(address(bank).balance, 0);
    }

    function test_ReentrancyFailsAfterFix() public {
        address bob = makeAddr("bob");
        address hacker = makeAddr("hacker");

        vm.deal(alice, 5 ether);
        vm.deal(bob, 5 ether);
        vm.prank(alice);
        bank.deposit{value: 5 ether}();
        vm.prank(bob);
        bank.deposit{value: 5 ether}();

        vm.deal(hacker, 1 ether);
        vm.startPrank(hacker);
        ReentrancyAttacker attacker = new ReentrancyAttacker(IBank(address(bank)));
        vm.expectRevert();
        attacker.attack{value: 1 ether}();
        vm.stopPrank();

        assertEq(address(bank).balance, 10 ether);
    }

    function test_CannotWithdrawTwice() public {
        vm.startPrank(alice);

        bank.deposit{value: 1 ether}();
        bank.withdraw();

        vm.expectRevert(bytes("no balance"));
        bank.withdraw();

        vm.stopPrank();

        assertEq(bank.balances(alice), 0);
        assertEq(alice.balance, 1 ether);
        assertEq(address(bank).balance, 0);
    }
}
