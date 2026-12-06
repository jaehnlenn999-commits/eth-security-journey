// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

//creating a smart contrct named SimpleStorage
contract SimpleStorage {
    //uint256-unsigned integer (non negative)
    //private-only this contract can directlyaccess the variable
    //Vslue-Variable name
    uint256 private value;
    //An event allows the contract to emit information that external aplications can monitor through blockchain logs
    event ValueChanged(uint256 newValue);
    //The function changes the stored number, if a set(X) is clled the contract stores x and emits an event

    function set(uint256 _value) external {
        value = _value;
        emit ValueChanged(_value);
    }

    //Get function retrieves the stored number

    function get() external view returns (uint256) {
        return value;
    }
}

//Notice 'view' tells solidity that this function reads the data without modyfying the blockchain state
