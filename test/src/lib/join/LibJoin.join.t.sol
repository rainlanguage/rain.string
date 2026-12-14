// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test} from "forge-std-1.16.2/src/Test.sol";

import {LibJoin} from "../../../../src/lib/join/LibJoin.sol";
import {LibJoinSlow} from "../../../lib/join/LibJoinSlow.sol";

contract LibJoinJoinTest is Test {
    function freeMemoryPointer() internal pure returns (uint256) {
        uint256 pointer;
        assembly ("memory-safe") {
            pointer := mload(0x40)
        }
        return pointer;
    }

    function testJoinReference(string[] memory parts) external pure {
        assertEq(LibJoin.join(parts), LibJoinSlow.joinSlow(parts));
    }

    function testJoinEmpty() external pure {
        assertEq(bytes(LibJoin.join(new string[](0))).length, 0);
    }

    function testJoinAllocatesOnlyTheResult(string[] memory parts) external pure {
        uint256 start = freeMemoryPointer();
        string memory joined = LibJoin.join(parts);
        uint256 length = bytes(joined).length;
        assertEq(freeMemoryPointer() - start, 0x20 + ((length + 0x1f) & ~uint256(0x1f)));
    }

    function testJoinZeroesTrailingPadding(string[] memory parts) external pure {
        uint256 start = freeMemoryPointer();
        assembly ("memory-safe") {
            mstore(0x40, start)
            for { let i := 0 } lt(i, 0x400) { i := add(i, 0x20) } { mstore(add(start, i), not(0)) }
        }
        string memory joined = LibJoin.join(parts);
        uint256 length = bytes(joined).length;
        uint256 end = 0x20 + ((length + 0x1f) & ~uint256(0x1f));
        for (uint256 i = 0x20 + length; i < end; i++) {
            uint256 b;
            assembly ("memory-safe") {
                b := byte(0, mload(add(joined, i)))
            }
            assertEq(b, 0);
        }
    }

    function testJoinCopiesEachByteOnce() external pure {
        string[] memory parts = new string[](64);
        for (uint256 i = 0; i < parts.length; i++) {
            parts[i] = string(new bytes(100));
        }
        uint256 start = freeMemoryPointer();
        LibJoinSlow.joinSlow(parts);
        uint256 slow = freeMemoryPointer() - start;
        start = freeMemoryPointer();
        LibJoin.join(parts);
        uint256 fast = freeMemoryPointer() - start;
        assertLt(fast * 16, slow);
    }
}
