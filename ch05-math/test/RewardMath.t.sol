// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, stdError} from "forge-std/Test.sol";
import {RewardMath} from "../src/RewardMath.sol";

contract RewardMathTest is Test {
    RewardMath rewardMath;

    function setUp() public {
        rewardMath = new RewardMath();
    }

    // Demonstrates precision loss from dividing first.
    function test_DivideFirstLosesPrecision() public view {
        uint256 amount = 199;
        uint256 ratePercent = 10;

        uint256 result = rewardMath.rewardDivFirst(amount, ratePercent);

        assertEq(result, 10);
    }

    // Multiplying first preserves more precision.
    function test_MultiplyFirstPreservesPrecision() public view {
        uint256 amount = 199;
        uint256 ratePercent = 10;

        uint256 result = rewardMath.rewardMulFirst(amount, ratePercent);

        assertEq(result, 19);
    }

    // Checked addition must revert on overflow.
    function test_CheckedAdditionRevertsOnOverflow() public {
        uint256 maximum = type(uint256).max;

        vm.expectRevert(stdError.arithmeticError);
        rewardMath.addChecked(maximum, 1);
    }

    // Unchecked addition wraps around.
    function test_UncheckedAdditionWrapsToZero() public view {
        uint256 maximum = type(uint256).max;

        uint256 result = rewardMath.addUnchecked(maximum, 1);

        assertEq(result, 0);
    }

    // Fuzz test: checked addition should match normal arithmetic
    // whenever the sum does not overflow.
    function testFuzz_CheckedAddition(uint128 a, uint128 b) public view {
        uint256 result = rewardMath.addChecked(a, b);

        assertEq(result, uint256(a) + uint256(b));
    }

    function testFuzz_MulFirstNeverBelowDivFirst(uint256 amount, uint256 ratePercent) public view {
        amount = bound(amount, 0, type(uint128).max);
        ratePercent = bound(ratePercent, 0, 100);

        assertGe(rewardMath.rewardMulFirst(amount, ratePercent), rewardMath.rewardDivFirst(amount, ratePercent));
    }
}
