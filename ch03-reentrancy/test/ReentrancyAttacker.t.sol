// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/VulnerableBank.sol";
import "../src/ReentrancyAttacker.sol";

contract ReentrancyTest is Test {
    VulnerableBank bank;
    address alice = address(0xA11CE);
    address bob = address(0xB0B);
    address hacker = address(0xBAD);

    function setUp() public {
        bank = new VulnerableBank();
        vm.deal(alice, 5 ether);
        vm.deal(bob, 5 ether);
        vm.prank(alice);
        bank.deposit{value: 5 ether}();
        vm.prank(bob);
        bank.deposit{value: 5 ether}();
    }

    function test_ReentrancyDrainsBank() public {
        vm.deal(hacker, 1 ether);
        vm.startPrank(hacker);
        ReentrancyAttacker attacker = new ReentrancyAttacker(IBank(address(bank)));
        attacker.attack{value: 1 ether}();
        vm.stopPrank();

        assertEq(address(bank).balance, 0);
        assertEq(address(attacker).balance, 11 ether);
    }
}
