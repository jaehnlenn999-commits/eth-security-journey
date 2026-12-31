// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Educational demo. Shows precision loss and unchecked overflow.
contract RewardMath {
    // reward = amount * ratePercent / 100

    function rewardDivFirst(uint256 amount, uint256 ratePercent) external pure returns (uint256) {
        return (amount / 100) * ratePercent; // divides first: loses precision
    }

    function rewardMulFirst(uint256 amount, uint256 ratePercent) external pure returns (uint256) {
        return (amount * ratePercent) / 100; // multiplies first: keeps precision
    }

    function addChecked(uint256 a, uint256 b) external pure returns (uint256) {
        return a + b;
    }

    function addUnchecked(uint256 a, uint256 b) external pure returns (uint256) {
        unchecked {
            return a + b;
        }
    }
}
