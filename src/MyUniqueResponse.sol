// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title MyUniqueResponse
/// @notice Handles anomaly alerts from the trap; only accepts calls from authorized traps
contract MyUniqueResponse {
    // ========= STATE =========
    address public owner;
    mapping(address => bool) public authorizedTraps;

    uint256 public totalAnomaliesHandled;
    uint256 public lastAnomalyBlock;
    uint256 public lastAnomalyTimestamp;

    struct AnomalyRecord {
        string discordName;
        uint256 baseFee;
        uint256 gasPrice;
        uint256 ratio;
        uint256 blockNumber;
        uint256 timestamp;
        uint256 recordId;
    }

    mapping(uint256 => AnomalyRecord) public anomalyHistory;

    // ========= EVENTS =========
    event TrapAuthorized(address indexed trap, bool status);
    event MismatchHandled(
        string indexed discordName,
        uint256 baseFee,
        uint256 gasPrice,
        uint256 ratio,
        uint256 indexed blockNumber,
        uint256 timestamp
    );
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    // ========= MODIFIERS =========
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier onlyTrap() {
        require(authorizedTraps[msg.sender], "Not authorized trap");
        _;
    }

    // ========= CONSTRUCTOR =========
    constructor() {
        owner = msg.sender;
    }

    // ========= ADMIN =========
    function setTrap(address trap, bool status) external onlyOwner {
        require(trap != address(0), "Invalid trap address");
        authorizedTraps[trap] = status;
        emit TrapAuthorized(trap, status);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid new owner");
        address oldOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }

    // ========= CORE =========
    function handleMismatch(bytes calldata data) external onlyTrap {
        (
            string memory discordName,
            uint256 baseFee,
            uint256 gasPrice,
            uint256 ratio,
            uint256 blockNumber,
            uint256 timestamp
        ) = abi.decode(data, (string, uint256, uint256, uint256, uint256, uint256));

        require(bytes(discordName).length > 0, "Invalid discord name");
        require(blockNumber > 0, "Invalid block number");

        uint256 recordId = totalAnomaliesHandled;

        anomalyHistory[recordId] = AnomalyRecord({
            discordName: discordName,
            baseFee: baseFee,
            gasPrice: gasPrice,
            ratio: ratio,
            blockNumber: blockNumber,
            timestamp: timestamp,
            recordId: recordId
        });

        totalAnomaliesHandled++;
        lastAnomalyBlock = blockNumber;
        lastAnomalyTimestamp = timestamp;

        emit MismatchHandled(discordName, baseFee, gasPrice, ratio, blockNumber, timestamp);
    }

    // ========= VIEWS =========
    function getAnomalyRecord(uint256 recordId) external view returns (AnomalyRecord memory) {
        require(recordId < totalAnomaliesHandled, "Invalid record ID");
        return anomalyHistory[recordId];
    }

    function getRecentAnomalies(uint256 count) external view returns (AnomalyRecord[] memory) {
        if (count > totalAnomaliesHandled) count = totalAnomaliesHandled;
        if (count > 100) count = 100;

        AnomalyRecord[] memory records = new AnomalyRecord[](count);
        for (uint256 i = 0; i < count; i++) {
            records[i] = anomalyHistory[totalAnomaliesHandled - 1 - i];
        }
        return records;
    }

    function getStats() external view returns (uint256 total, uint256 lastBlock, uint256 lastTime) {
        return (totalAnomaliesHandled, lastAnomalyBlock, lastAnomalyTimestamp);
    }

    function isTrapAuthorized(address trap) external view returns (bool) {
        return authorizedTraps[trap];
    }
}
