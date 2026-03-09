// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import "../interfaces/IAirdrop.sol";

abstract contract MerkleAirdrop is IAirdrop {
    bytes32 public merkleRoot;
    mapping(address => bool) public claimed;

    function _setMerkleRoot(bytes32 root) internal {
        merkleRoot = root;
        emit MerkleRootSet(root);
    }

    function _claim(bytes32[] calldata proof, uint256 amount) internal {
        bytes32 leaf = keccak256(abi.encodePacked(msg.sender, amount));
        require(MerkleProof.verify(proof, merkleRoot, leaf), "Invalid proof");
        require(!claimed[msg.sender], "Already claimed");
        
        claimed[msg.sender] = true;
        emit Claim(msg.sender, amount);
    }
}
