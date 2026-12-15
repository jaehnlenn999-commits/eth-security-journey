// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/OwnedStorage.sol";

contract OwnedStorageTest is Test {
    OwnedStorage store;
    address stranger = address(0xBEEF);

    function setUp() public {
        store = new OwnedStorage();
    }

    function test_TransferOwnership() public {
        address newOwner = address(0xCAFE);
        store.transferOwnership(newOwner);

        assertEq(store.owner(), address(this));
        assertEq(store.pendingOwner(), newOwner);

        vm.prank(newOwner);
        store.acceptOwnership();
        assertEq(store.owner(), newOwner);

        vm.prank(newOwner);
        store.set(7);
        assertEq(store.get(), 7);

        vm.expectRevert("not owner");
        store.set(8);
    }

    function test_WrongAddressNeverGainsControl() public {
        store.transferOwnership(address(0xDEAD)); // typo / wrong address
        store.transferOwnership(address(0xCAFE)); // corrected proposal

        vm.prank(address(0xDEAD));
        vm.expectRevert("not pending owner");
        store.acceptOwnership();

        vm.prank(address(0xCAFE));
        store.acceptOwnership();
        assertEq(store.owner(), address(0xCAFE));
    }

    function test_OwnerIsDeployer() public view {
        assertEq(store.owner(), address(this));
    }

    function test_OwnerCanSet() public {
        store.set(42);
        assertEq(store.get(), 42);
    }

    function test_StrangerCannotSet() public {
        vm.prank(stranger);
        vm.expectRevert("not owner");
        store.set(999);
    }

    function test_CannotTransferToZeroAddress() public {
        vm.expectRevert(bytes("zero address"));

        store.transferOwnership(address(0));
    }

    function test_OwnershipTransferAndAccessControl() public {
        address newOwner = address(0xB0B);

        // 1. Current owner proposes a new owner
        store.transferOwnership(newOwner);

        // 2. Verify ownership has not changed yet
        assertEq(store.owner(), address(this));
        assertEq(store.pendingOwner(), newOwner);

        // 3. New owner accepts ownership
        vm.prank(newOwner);
        store.acceptOwnership();

        // 4. Verify ownership transfer
        assertEq(store.owner(), newOwner);
        assertEq(store.pendingOwner(), address(0));

        // 5. New owner successfully updates storage
        vm.prank(newOwner);
        store.set(777);

        assertEq(store.get(), 777);

        // 6. Previous owner attempts to update storage
        vm.expectRevert(bytes("not owner"));
        store.set(999);

        // 7. Verify previous owner's attempt changed nothing
        assertEq(store.get(), 777);
    }

    function testFuzz_NonOwnerCannotTransfer(address caller) public {
        // Exclude the actual owner
        vm.assume(caller != address(this));

        // Expect the access-control revert
        vm.expectRevert(bytes("not owner"));

        // Simulate the unauthorized caller
        vm.prank(caller);

        // Attempt ownership transfer
        store.transferOwnership(address(0xCAFE));

        // Verify ownership remains unchanged
        assertEq(store.owner(), address(this));
    }
}
