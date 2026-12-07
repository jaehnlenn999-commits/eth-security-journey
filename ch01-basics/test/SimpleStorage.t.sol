// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

//importing Foundrys testing framework
//our actual SimpleStorage contract
import "forge-std/Test.sol";
import "../src/SimpleStorage.sol";

//creating a separate contract for specifically for testing 'is Test' means inheriting functionality from Foundry's testing framework
contract SimpleStorageTest is Test {
    SimpleStorage store; //we declare a variable that will hold our deployed SimpleStorage contract instance

    //Foundry automatically executes setUp() before every test. it deploys a fresh instance of our contract for each test
    function setUp() public {
        store = new SimpleStorage();
    }

    //Verification of the contract, store 42, retrieve the stored value, assertEq() checks whether the retrieved value equals 42. if matching the test passes, otherwise Fail.
    function test_SetAndGet() public {
        store.set(42);
        assertEq(store.get(), 42);
    }

    function testFuzz_SetAndGet(uint256 x) public {
        store.set(x);
        assertEq(store.get(), x);
    }

    function test_StoreZero() public {
        store.set(0);
        assertEq(store.get(), 0);
    }

    function test_UpdateValue() public {
        store.set(50);
        store.set(100);

        assertEq(store.get(), 100);
    }

    function test_InitialValueIsZero() public view {
        assertEq(store.get(), 0);
    }

    function test_AnyoneCanOverwrite() public {
        store.set(100);

        vm.prank(address(0xBEEF));
        store.set(999);

        assertEq(store.get(), 999);
    }

    function test_EventEmission() public {
        vm.expectEmit(false, false, false, true);

        emit SimpleStorage.ValueChanged(500);

        store.set(500);
    }
}
