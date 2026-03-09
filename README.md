# EvictionVault - Modular & Secure Smart Contract

A modularized and security-hardened multisig vault implementation, refactored from a monolithic structure into a maintainable, multi-file architecture.

## Architecture Overveiw

The project has been decomposed into a logically structured directory system:

### Interfaces (`src/interfaces/`)
- **`IMultisig.sol`**: Defines the core multisig transaction lifecycle and events.
- **`IAirdrop.sol`**: Defines the Merkle-based airdrop claim mechanism.
- **`IVault.sol`**: Defines standard deposit and withdrawal logic.

### Modules (`src/modules/`)
- **`MultisigCore.sol`**: Handles owner management and access control (`onlyOwner`, `onlySelf`).
- **`TimelockExecution.sol`**: Enforces a mandatory 1-hour timelock on all multisig transactions.
- **`MerkleAirdrop.sol`**: Manages the Merkle root and verified claim logic.
- **`SignatureUtils.sol`**: A utility library using OpenZeppelin v5 `MessageHashUtils` and `ECDSA` for secure signature verification.
- **`PauseModule.sol`**: Implements emergency pausability.

### Core Contract
- **`EvictionVault.sol`**: The main entry point that inherits all modules and implements the high-level logic.

## Implemented Security Fixes

The following critical vulnerabilities were identified and resolved:
1. **Unauthorized Access**: `setMerkleRoot`, `emergencyWithdrawAll`, `pause`, and `unpause` are now restricted to `onlySelf`. They can **only** be called by the contract itself through the multisig `executeTransaction` flow.
2. **Public Drain Prevention**: Restricted sensitive administrative functions to multisig governance.
3. **Phishing Protection**: Replaced `tx.origin` with `msg.sender` in the `receive()` function to ensure deposits are attributed to the direct caller.
4. **Gas Limit Safety**: Replaced all `.transfer()` calls with `.call{value: ...}("")` to support smart contract wallets (e.g., Gnosis Safe, Argent).
5. **Timelock Enforcement**: Introduced a mandatory 1-hour delay between a transaction reaching the threshold and its execution, allowing owners time to react to malicious proposals.

## Testing

A suite of positive tests has been implemented in `test/EvictionVault.t.sol` covering:
- Successful deposits and withdrawals.
- Full multisig transaction lifecycle (Submit -> Confirm -> Timelock -> Execute).
- Governed administrative actions (e.g., pausing the vault via multisig).
- Merkle airdrop claims.

### Run Tests
```bash
forge test
```

## Setup & Compilation
1. Install OpenZeppelin Contracts:
   ```bash
   forge install openzeppelin/openzeppelin-contracts --no-commit
   ```
2. Build the project:
   ```bash
   forge build
   ```

The project uses a `remappings.txt` file to resolve OpenZeppelin imports correctly.
