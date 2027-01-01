// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SecureBank} from "../../src/SecureBank.sol";

contract BankHandler is Test {
    SecureBank public bank;
    address[] public actors;
    uint256 public ghostDeposited;
    uint256 public ghostWithdrawn;

    constructor(SecureBank _bank) {
        bank = _bank;
        actors.push(makeAddr("actor1"));
        actors.push(makeAddr("actor2"));
        actors.push(makeAddr("actor3"));
    }

    function deposit(uint256 actorSeed, uint256 amount) external {
        address actor = actors[actorSeed % actors.length];
        amount = bound(amount, 1, 100 ether);
        vm.deal(actor, amount);
        vm.prank(actor);
        bank.deposit{value: amount}();
        ghostDeposited += amount;
    }

    function withdraw(uint256 actorSeed) external {
        address actor = actors[actorSeed % actors.length];
        uint256 bal = bank.balances(actor);
        if (bal == 0) return;
        vm.prank(actor);
        bank.withdraw();
        ghostWithdrawn += bal;
    }

    function sumOfBalances() external view returns (uint256 total) {
        for (uint256 i; i < actors.length; i++) {
            total += bank.balances(actors[i]);
        }
    }
}
