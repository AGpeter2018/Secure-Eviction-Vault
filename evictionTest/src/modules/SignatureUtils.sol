// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

library SignatureUtils {
    using ECDSA for bytes32;
    using MessageHashUtils for bytes32;

    function verifySignature(
        bytes32 messageHash,
        address signer,
        bytes memory signature
    ) internal pure returns (bool) {
        return messageHash.toEthSignedMessageHash().recover(signature) == signer;
    }
}
