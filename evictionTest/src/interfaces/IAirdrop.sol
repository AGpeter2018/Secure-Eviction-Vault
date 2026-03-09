// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAirdrop {
    event MerkleRootSet(bytes32 indexed newRoot);
    event Claim(address indexed claimant, uint256 amount);

    function setMerkleRoot(bytes32 root) external;
    function claim(bytes32[] calldata proof, uint256 amount) external;
}
