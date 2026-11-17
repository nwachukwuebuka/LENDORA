// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

///////////////////////////////////////////////////////
///    IMPORTS
///////////////////////////////////////////////////////
import {Script} from "forge-std/Script.sol";
import {Lending} from "src/Lending.sol";
import {console2} from "forge-std/console2.sol";

contract DeployLending is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address oracle = vm.envAddress("ORACLE_ADDRESS");

        vm.startBroadcast(privateKey);
        Lending lend = new Lending(oracle);

        console2.log("Lending deployed at:", address(lend));
        console2.log("Oracle address:", oracle);

        vm.stopBroadcast();
    }
}
