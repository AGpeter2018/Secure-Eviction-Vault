// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../interfaces/IMultisig.sol";

abstract contract MultisigCore is IMultisig {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public threshold;
    uint256 public txCount;

    mapping(uint256 => mapping(address => bool)) public confirmed;
    mapping(uint256 => Transaction) public transactions;

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not owner");
        _;
    }

    modifier onlySelf() {
        require(msg.sender == address(this), "Only contract itself");
        _;
    }

    function _initMultisig(address[] memory _owners, uint256 _threshold) internal {
        require(_owners.length > 0, "No owners");
        require(_threshold > 0 && _threshold <= _owners.length, "Invalid threshold");

        for (uint i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Owner not unique");
            isOwner[owner] = true;
            owners.push(owner);
        }
        threshold = _threshold;
    }

    function _submitTransaction(address to, uint256 value, bytes calldata data) internal returns (uint256) {
        uint256 id = txCount++;
        transactions[id] = Transaction({
            to: to,
            value: value,
            data: data,
            executed: false,
            confirmations: 0,
            submissionTime: block.timestamp,
            executionTime: 0
        });
        emit Submission(id);
        return id;
    }

    function _confirmTransaction(uint256 txId) internal {
        require(!transactions[txId].executed, "Already executed");
        require(!confirmed[txId][msg.sender], "Already confirmed");
        
        confirmed[txId][msg.sender] = true;
        transactions[txId].confirmations++;
        
        emit Confirmation(txId, msg.sender);
    }
}
