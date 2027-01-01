// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SecureBank} from "../src/SecureBank.sol";
import {BankHandler} from "./handlers/BankHandler.sol";

contract BankInvariantTest is Test {
    SecureBank bank;
    BankHandler handler;

    function setUp() public {
        bank = new SecureBank();
        handler = new BankHandler(bank);
        targetContract(address(handler));
    }

    function invariant_BankHoldsExactlyWhatItOwes() public view {
        assertEq(address(bank).balance, handler.sumOfBalances());
    }

    function invariant_GhostAccountingMatches() public view {
        assertEq(address(bank).balance, handler.ghostDeposited() - handler.ghostWithdrawn());
    }
}
