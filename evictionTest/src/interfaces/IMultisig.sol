// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMultisig {
    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
        uint256 submissionTime;
        uint256 executionTime;
    }

    event Submission(uint256 indexed txId);
    event Confirmation(uint256 indexed txId, address indexed owner);
    event Execution(uint256 indexed txId);

    function submitTransaction(address to, uint256 value, bytes calldata data) external;
    function confirmTransaction(uint256 txId) external;
    function executeTransaction(uint256 txId) external;
}
