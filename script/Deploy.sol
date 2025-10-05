// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MyUniqueTrap.sol";
import "../src/MyUniqueResponse.sol";

/// @title Deployment Script for Drosera MyUnique Trap + Response System
contract DeployMyUniqueSystem is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deploying from:", deployer);
        console.log("Balance:", deployer.balance);

        vm.startBroadcast(deployerPrivateKey);

        MyUniqueResponse response = new MyUniqueResponse();
        console.log("Response Contract:", address(response));

        MyUniqueTrap trap = new MyUniqueTrap();
        console.log("Trap Contract:", address(trap));

        // Authorize trap in the response contract automatically
        response.setTrap(address(trap), true);
        console.log("Trap authorized in response contract");

        vm.stopBroadcast();

        console.log("\n=== DEPLOYMENT SUMMARY ===");
        console.log("Trap Contract:", address(trap));
        console.log("Response Contract:", address(response));
        console.log("Owner:", deployer);
    }
}
