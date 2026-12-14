// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

/// A linked list of strings, newest first: a pointer to a one-word node whose
/// high 128 bits point to the previous node and low 128 bits to the string.
/// Zero is the empty list.
type StringList is uint256;

/// @title LibStringList
/// @notice Builds a string from many parts with one word per part and one
/// copy of each byte, where accumulating `string.concat` copies the whole
/// accumulator on every step.
library LibStringList {
    /// @param list The list to append to.
    /// @param part The string to append. Its memory MUST NOT change before
    /// `join`, which reads it then.
    /// @return The list with `part` last.
    function append(StringList list, string memory part) internal pure returns (StringList) {
        StringList appended;
        assembly ("memory-safe") {
            appended := mload(0x40)
            mstore(appended, or(shl(128, list), part))
            mstore(0x40, add(appended, 0x20))
        }
        return appended;
    }

    /// @param list The list to join.
    /// @return Every part of `list` concatenated, in append order.
    function join(StringList list) internal pure returns (string memory) {
        string memory joined;
        assembly ("memory-safe") {
            let length := 0
            for { let node := list } node { node := shr(128, mload(node)) } {
                length := add(length, mload(and(mload(node), 0xffffffffffffffffffffffffffffffff)))
            }
            joined := mload(0x40)
            let size := and(add(length, 0x1f), not(0x1f))
            mstore(add(joined, size), 0)
            mstore(joined, length)
            mstore(0x40, add(add(joined, 0x20), size))
            let cursor := add(add(joined, 0x20), length)
            for { let node := list } node { node := shr(128, mload(node)) } {
                let part := and(mload(node), 0xffffffffffffffffffffffffffffffff)
                let partLength := mload(part)
                cursor := sub(cursor, partLength)
                mcopy(cursor, add(part, 0x20), partLength)
            }
        }
        return joined;
    }
}
