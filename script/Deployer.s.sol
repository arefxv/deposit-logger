// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script} from "forge-std/Script.sol";
import {DepositLogger} from  "../src/DepositLogger.sol";

contract DeployDepositLogger is Script {
    function run() external returns (DepositLogger) {
        
        vm.startBroadcast();
        
        DepositLogger logger = new DepositLogger();
        
        console.log("DepositLogger deployed at:", address(logger));
        console.log("Owner:", logger.owner());
        
        vm.stopBroadcast();
        
        return logger;
    }
}
