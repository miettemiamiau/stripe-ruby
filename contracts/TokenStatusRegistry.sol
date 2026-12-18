// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract TokenStatusRegistry {
    address public immutable owner;

    event AccountTokenStatusRecorded(bytes32 indexed recordId, bool used);

    constructor() {
        owner = msg.sender;
    }

    fallback() external {
        require(msg.sender == owner, "only owner");
        require(msg.data.length == 33, "invalid status record");
        require(uint8(msg.data[32]) <= 1, "invalid used value");

        bytes32 recordId;
        assembly {
            recordId := calldataload(0)
        }

        emit AccountTokenStatusRecorded(recordId, uint8(msg.data[32]) == 1);
    }

    receive() external payable {
        revert("status data required");
    }
}
