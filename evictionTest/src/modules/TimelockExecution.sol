// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

abstract contract TimelockExecution {
    uint256 public constant TIMELOCK_DURATION = 1 hours;

    mapping(uint256 => uint256) public executionTime;

    function _setExecutionTime(uint256 txId) internal {
        executionTime[txId] = block.timestamp + TIMELOCK_DURATION;
    }

    function _isReady(uint256 txId) internal view returns (bool) {
        return executionTime[txId] != 0 && block.timestamp >= executionTime[txId];
    }
}
