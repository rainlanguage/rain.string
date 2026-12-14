// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

/// @title LibStringListSlow
/// @notice Accumulating `string.concat` reference for `LibStringList`.
library LibStringListSlow {
    function joinSlow(string[] memory parts) internal pure returns (string memory) {
        string memory joined = "";
        for (uint256 i = 0; i < parts.length; i++) {
            joined = string.concat(joined, parts[i]);
        }
        return joined;
    }
}
