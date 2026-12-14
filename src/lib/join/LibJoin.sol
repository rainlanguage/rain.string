// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

import {LibBytes, Pointer} from "rain-solmem-0.1.28/src/lib/LibBytes.sol";
import {LibMemCpy} from "rain-solmem-0.1.28/src/lib/LibMemCpy.sol";

/// @title LibJoin
/// @notice Concatenates many strings with one allocation, where accumulating
/// `string.concat` copies the whole accumulator on every step.
library LibJoin {
    /// @param parts The strings to concatenate, in order.
    /// @return The concatenation.
    function join(string[] memory parts) internal pure returns (string memory) {
        uint256 length = 0;
        for (uint256 i = 0; i < parts.length; i++) {
            length += bytes(parts[i]).length;
        }
        string memory joined;
        assembly ("memory-safe") {
            joined := mload(0x40)
            let size := and(add(length, 0x1f), not(0x1f))
            mstore(add(joined, size), 0)
            mstore(joined, length)
            mstore(0x40, add(add(joined, 0x20), size))
        }
        Pointer cursor = LibBytes.dataPointer(bytes(joined));
        for (uint256 i = 0; i < parts.length; i++) {
            bytes memory part = bytes(parts[i]);
            LibMemCpy.unsafeCopyBytesTo(LibBytes.dataPointer(part), cursor, part.length);
            cursor = Pointer.wrap(Pointer.unwrap(cursor) + part.length);
        }
        return joined;
    }
}
