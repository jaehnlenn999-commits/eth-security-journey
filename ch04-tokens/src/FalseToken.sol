// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract FalseToken {
    mapping(address => uint256) public balanceOf;

    function transferFrom(address, address, uint256) external pure returns (bool) {
        return false;
    }
}
