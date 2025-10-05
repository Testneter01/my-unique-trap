// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

/// @title MyUniqueTrap
/// @notice Detects anomalies in gas price vs base fee using a threshold filter
/// @dev Designed for Drosera - monitors tx.gasprice vs block.basefee deviations
contract MyUniqueTrap is ITrap {
    // ========= CONFIGURATION =========
    string constant DISCORD_NAME = "defiengr05";
    uint256 constant VERSION = 1;
    uint256 public constant THRESHOLD = 2; // multiplier (gasPrice/baseFee > THRESHOLD)
    uint256 public constant STDEV_MULT = 2;
    uint256 public constant SAMPLE_SIZE = 5;

    // ========= EVENTS =========
    event AnomalyDetected(uint256 baseFee, uint256 gasPrice, uint256 ratio, uint256 blockNumber, uint256 timestamp);

    // ========= TRAP INTERFACE =========
    function collect() external view override returns (bytes memory) {
        uint256 baseFee = block.basefee;
        uint256 gasPrice = tx.gasprice;
        uint256 ratio = baseFee == 0 ? 0 : (gasPrice * 1e18) / baseFee; // scaled by 1e18

        return abi.encode(VERSION, baseFee, gasPrice, ratio, block.number, block.timestamp, DISCORD_NAME);
    }

    function shouldRespond(bytes[] calldata data)
        external
        pure
        override
        returns (bool shouldTrigger, bytes memory responseData)
    {
        if (data.length == 0) return (false, "");

        (
            uint256 version,
            uint256 baseFee,
            uint256 gasPrice,
            uint256 ratio,
            uint256 blockNumber,
            uint256 timestamp,
            string memory discordName
        ) = abi.decode(data[0], (uint256, uint256, uint256, uint256, uint256, uint256, string));

        if (version != VERSION || bytes(discordName).length == 0) return (false, "");

        bool thresholdBreach = ratio > (THRESHOLD * 1e18);
        shouldTrigger = thresholdBreach;

        if (shouldTrigger) {
            responseData = abi.encode(discordName, baseFee, gasPrice, ratio, blockNumber, timestamp);
            return (true, responseData);
        }
        return (false, "");
    }

    // ========= HELPERS =========
    function getConfig() external pure returns (uint256, uint256, uint256) {
        return (THRESHOLD, STDEV_MULT, SAMPLE_SIZE);
    }

    function getDiscordName() external pure returns (string memory) {
        return DISCORD_NAME;
    }
}
