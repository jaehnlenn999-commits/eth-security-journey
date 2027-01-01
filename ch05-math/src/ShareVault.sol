// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "./IERC20.sol";

// VULNERABLE DEMO. DO NOT DEPLOY.
contract ShareVault {
    IERC20 public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    constructor(IERC20 _asset) {
        asset = _asset;
    }

    function deposit(uint256 amount) external returns (uint256 minted) {
        uint256 assets = asset.balanceOf(address(this));
        minted = totalShares == 0 ? amount : (amount * totalShares) / assets;
        shares[msg.sender] += minted;
        totalShares += minted;
        require(asset.transferFrom(msg.sender, address(this), amount), "transfer failed");
    }

    function withdraw(uint256 shareAmount) external returns (uint256 out) {
        out = (shareAmount * asset.balanceOf(address(this))) / totalShares;
        shares[msg.sender] -= shareAmount;
        totalShares -= shareAmount;
        require(asset.transfer(msg.sender, out), "transfer failed");
    }
}
