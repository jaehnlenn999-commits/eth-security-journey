// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// VULNERABLE DEMO. DO NOT DEPLOY.
contract TxOriginWallet {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}

    function transferTo(address payable to, uint256 amount) external {
        require(msg.sender == owner, "not owner");
        (bool ok,) = to.call{value: amount}("");
        require(ok, "send failed");
    }
}
