// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

//Contract declaration
contract OwnedStorage {
    //state variables
    address public owner;
    uint256 private value;

    //
    event ValueChanged(uint256 newValue);

    //(constructor) A5.000000 function, Owner is set to the EOA or Contract that initiated the first call during contract deployment
    constructor() {
        owner = msg.sender;
    }

    address public pendingOwner;
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "zero address");
        pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner, newOwner);
    }

    function acceptOwnership() external {
        require(msg.sender == pendingOwner, "not pending owner");
        emit OwnershipTransferred(owner, msg.sender);
        owner = msg.sender;
        pendingOwner = address(0);
    }

    //(Modifier) onlyOwner is declared to check whether the callers address matches the owners address else the trnsaction riverts to with not owner.
    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _; //location where the functions code execute
    }

    //(Set function)- contract can be celled externally, but modifier controls who is allowed to execute its logic and emit an event.
    function set(uint256 _value) external onlyOwner {
        value = _value;
        emit ValueChanged(_value);
    }

    //(get fuction)- the currently stored value can be called externally on read state without modyfying it
    function get() external view returns (uint256) {
        return value;
    }
}
