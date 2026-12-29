// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;

    address deployer = makeAddr("Alice");
    address recipient = makeAddr("Bob");
    address spender = makeAddr("Charlie");

    uint256 constant INITIAL_SUPPLY = 1000 ether;

    function setUp() public {
        vm.prank(deployer);
        token = new MyToken(INITIAL_SUPPLY);
    }

    // 1. Alice transfers tokens to Bob.
    function test_AliceCanTransfer() public {
        uint256 amount = 100 ether;

        vm.prank(deployer);
        bool success = token.transfer(recipient, amount);

        assertTrue(success);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY - amount);
        assertEq(token.balanceOf(recipient), amount);
    }

    // 2. Alice cannot transfer more than her balance.
    function test_TransferAboveBalanceReverts() public {
        uint256 amount = INITIAL_SUPPLY + 1;

        vm.prank(deployer);
        vm.expectRevert(bytes("insufficient balance"));
        token.transfer(recipient, amount);
    }

    // 3. Alice approves Charlie, who transfers tokens to Bob.
    function test_ApproveAndTransferFrom() public {
        uint256 amount = 100 ether;

        vm.prank(deployer);
        bool approved = token.approve(spender, amount);

        assertTrue(approved);
        assertEq(token.allowance(deployer, spender), amount);

        vm.prank(spender);
        bool success = token.transferFrom(deployer, recipient, amount);

        assertTrue(success);
        assertEq(token.balanceOf(deployer), INITIAL_SUPPLY - amount);
        assertEq(token.balanceOf(recipient), amount);

        // Allowance should decrease by the amount spent.
        assertEq(token.allowance(deployer, spender), 0);
    }

    // 4. Charlie cannot spend more than Alice approved.
    function test_TransferFromAboveAllowanceReverts() public {
        uint256 approvedAmount = 100 ether;
        uint256 transferAmount = 150 ether;

        vm.prank(deployer);
        token.approve(spender, approvedAmount);

        vm.prank(spender);
        vm.expectRevert(bytes("insufficient allowance"));
        token.transferFrom(deployer, recipient, transferAmount);
    }

    function test_TransferToZeroAddressReverts() public {
        vm.prank(deployer);
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "zero address"));

        token.transfer(address(0), 10 ether);
    }

    function test_IncreaseAllowance() public {
        vm.prank(deployer);
        token.approve(spender, 100 ether);

        vm.prank(deployer);
        token.increaseAllowance(spender, 50 ether);

        assertEq(token.allowance(deployer, spender), 150 ether);
    }

    function test_DecreaseAllowance() public {
        vm.prank(deployer);
        token.approve(spender, 100 ether);

        vm.prank(deployer);
        token.decreaseAllowance(spender, 40 ether);

        assertEq(token.allowance(deployer, spender), 60 ether);
    }

    function test_DecreaseAllowanceBelowZeroReverts() public {
        vm.prank(deployer);
        token.approve(spender, 0);

        vm.expectRevert(bytes("decreased allowance below zero"));
        vm.prank(deployer);
        token.decreaseAllowance(spender, 1 ether);
    }

    function test_TransferFromToZeroAddressReverts() public {
        vm.prank(deployer);
        token.approve(spender, 10 ether);

        vm.prank(spender);
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "zero address"));

        token.transferFrom(deployer, address(0), 10 ether);
    }

    // 5. Fuzz: total balance remains constant after a valid transfer.
    function testFuzz_TransferPreservesTotalBalance(uint256 rawAmount) public {
        uint256 amount = bound(rawAmount, 0, INITIAL_SUPPLY);

        uint256 aliceBefore = token.balanceOf(deployer);
        uint256 bobBefore = token.balanceOf(recipient);

        vm.prank(deployer);
        token.transfer(recipient, amount);

        uint256 aliceAfter = token.balanceOf(deployer);
        uint256 bobAfter = token.balanceOf(recipient);

        assertEq(aliceAfter + bobAfter, aliceBefore + bobBefore);
    }
}
