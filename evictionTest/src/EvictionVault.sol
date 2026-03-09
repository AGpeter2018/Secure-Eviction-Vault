// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IMultisig.sol";
import "./interfaces/IAirdrop.sol";
import "./interfaces/IVault.sol";
import "./modules/MultisigCore.sol";
import "./modules/TimelockExecution.sol";
import "./modules/MerkleAirdrop.sol";
import "./modules/SignatureUtils.sol";
import "./modules/PauseModule.sol";

contract EvictionVault is MultisigCore, TimelockExecution, MerkleAirdrop, PauseModule, IVault {
    using SignatureUtils for bytes32;

    mapping(address => uint256) public balances;
    uint256 public totalVaultValue;

    constructor(address[] memory _owners, uint256 _threshold) payable {
        _initMultisig(_owners, _threshold);
        totalVaultValue = msg.value;
    }

    receive() external payable {
        _deposit(msg.sender, msg.value);
    }

    function deposit() external payable {
        _deposit(msg.sender, msg.value);
    }

    function _deposit(address caller, uint256 amount) internal {
        balances[caller] += amount;
        totalVaultValue += amount;
        emit Deposit(caller, amount);
    }

    function withdraw(uint256 amount) external whenNotPaused {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        totalVaultValue -= amount;
        (bool s,) = payable(msg.sender).call{value: amount}("");
        require(s, "Transfer failed");
        emit Withdrawal(msg.sender, amount);
    }

    function submitTransaction(address to, uint256 value, bytes calldata data) external whenNotPaused onlyOwner {
        uint256 id = _submitTransaction(to, value, data);
        _confirmTransaction(id);
    }

    function confirmTransaction(uint256 txId) external whenNotPaused onlyOwner {
        _confirmTransaction(txId);
        if (transactions[txId].confirmations == threshold) {
            _setExecutionTime(txId);
        }
    }

    function executeTransaction(uint256 txId) external whenNotPaused {
        Transaction storage txn = transactions[txId];
        require(txn.confirmations >= threshold, "Threshold not met");
        require(!txn.executed, "Already executed");
        require(_isReady(txId), "Timelock not passed");

        txn.executed = true;
        (bool s,) = txn.to.call{value: txn.value}(txn.data);
        require(s, "Execution failed");
        emit Execution(txId);
    }

    function setMerkleRoot(bytes32 root) external onlySelf {
        _setMerkleRoot(root);
    }

    function claim(bytes32[] calldata proof, uint256 amount) external whenNotPaused {
        _claim(proof, amount);
        (bool s,) = payable(msg.sender).call{value: amount}("");
        require(s, "Transfer failed");
        totalVaultValue -= amount;
    }

    function verifySignature(
        address signer,
        bytes32 messageHash,
        bytes memory signature
    ) external pure returns (bool) {
        return messageHash.verifySignature(signer, signature);
    }

    function emergencyWithdrawAll() external onlySelf {
        uint256 balance = address(this).balance;
        (bool s,) = payable(msg.sender).call{value: balance}("");
        require(s, "Transfer failed");
        totalVaultValue = 0;
    }

    function pause() external onlySelf {
        _pause();
    }

    function unpause() external onlySelf {
        _unpause();
    }
}