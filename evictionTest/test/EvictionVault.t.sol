// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {EvictionVault} from "../src/EvictionVault.sol";

contract EvictionVaultTest is Test {
    EvictionVault public vault;
    address[] public owners;
    uint256 public threshold = 2;

    address public owner1 = address(0x1);
    address public owner2 = address(0x2);
    address public user1 = address(0x3);

    function setUp() public {
        owners = new address[](2);
        owners[0] = owner1;
        owners[1] = owner2;

        vault = new EvictionVault{value: 1 ether}(owners, threshold);
        
        vm.deal(user1, 10 ether);
    }

    // 1. Positive Test: Deposit
    function test_Deposit() public {
        vm.prank(user1);
        vault.deposit{value: 1 ether}();
        assertEq(vault.balances(user1), 1 ether);
        assertEq(vault.totalVaultValue(), 2 ether);
    }

    // 2. Positive Test: Withdrawal
    function test_Withdraw() public {
        vm.startPrank(user1);
        vault.deposit{value: 1 ether}();
        vault.withdraw(0.5 ether);
        vm.stopPrank();

        assertEq(vault.balances(user1), 0.5 ether);
        assertEq(vault.totalVaultValue(), 1.5 ether);
    }

    // 3. Positive Test: Submit and Confirm
    function test_SubmitAndConfirm() public {
        vm.prank(owner1);
        vault.submitTransaction(user1, 1 ether, "");
        
        uint256 txId = 0;
        (,,, bool executed, uint256 confirmations,,) = vault.transactions(txId);
        assertEq(confirmations, 1);
        assertFalse(executed);

        vm.prank(owner2);
        vault.confirmTransaction(txId);

        (,,, executed, confirmations,,) = vault.transactions(txId);
        assertEq(confirmations, 2);
    }

    // 4. Positive Test: Execute after Timelock
    function test_ExecuteAfterTimelock() public {
        vm.prank(owner1);
        vault.submitTransaction(user1, 1 ether, "");
        
        vm.prank(owner2);
        vault.confirmTransaction(0);

        // Advance time by 1 hour + 1 second
        vm.warp(block.timestamp + 1 hours + 1 seconds);

        uint256 initialBalance = user1.balance;
        vault.executeTransaction(0);
        
        assertEq(user1.balance, initialBalance + 1 ether);
    }

    // 5. Positive Test: Governing Admin Function (Pause via Multisig)
    function test_GovernedPause() public {
        // Data for vault.pause()
        bytes memory data = abi.encodeWithSignature("pause()");
        
        vm.prank(owner1);
        vault.submitTransaction(address(vault), 0, data);
        
        vm.prank(owner2);
        vault.confirmTransaction(0);

        vm.warp(block.timestamp + 1 hours + 1 seconds);
        vault.executeTransaction(0);

        assertTrue(vault.paused());
    }

    // 6. Positive Test: Merkle Claim
    function test_MerkleClaim() public {
        uint256 amount = 0.5 ether;
        bytes32 leaf = keccak256(abi.encodePacked(user1, amount));
        
        // Single leaf tree, root is just the leaf
        bytes32 root = leaf;
        bytes32[] memory proof = new bytes32[](0);

        // Set root via multisig (Governance)
        bytes memory data = abi.encodeWithSignature("setMerkleRoot(bytes32)", root);
        vm.prank(owner1);
        vault.submitTransaction(address(vault), 0, data);
        vm.prank(owner2);
        vault.confirmTransaction(0);
        vm.warp(block.timestamp + 1 hours + 1 seconds);
        vault.executeTransaction(0);

        assertEq(vault.merkleRoot(), root);

        // User claims
        uint256 balanceBefore = user1.balance;
        vm.prank(user1);
        vault.claim(proof, amount);
        
        assertEq(user1.balance, balanceBefore + amount);
        assertTrue(vault.claimed(user1));
    }
}
