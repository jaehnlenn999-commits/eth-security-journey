// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "./IERC20.sol";

// VULNERABLE DEMO. DO NOT DEPLOY.
contract SecureShareVault {
    IERC20 public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    constructor(IERC20 _asset) {
        asset = _asset;
    }

    uint256 public constant MIN_SHARES = 1000;

    function deposit(uint256 amount) external returns (uint256 minted) {
        uint256 assets = asset.balanceOf(address(this));

        if (totalShares == 0) {
            require(amount > MIN_SHARES, "first deposit too small");
            minted = amount - MIN_SHARES;
            shares[address(0)] = MIN_SHARES; // locked forever
            totalShares = MIN_SHARES;
        } else {
            minted = (amount * totalShares) / assets;
        }

        require(minted > 0, "zero shares");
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
