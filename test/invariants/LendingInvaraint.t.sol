// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

///////////////////////////////////////////////////////
///    IMPORTS
///////////////////////////////////////////////////////
import {LendingSetUp} from "../helpers/LendingSetUp.sol";
import{StdInvariant} from "forge-std/StdInvariant.sol";
import{console2} from "forge-std/console2.sol";
import{Math} from "@openzeppelin/contracts/utils/math/Math.sol";



contract LendingInvarint is StdInvariant, LendingSetUp{


    // can lend only from $1000 and above worth of token
    function invariant_MinDepositRegardlessOfWethPrice() public {
        uint256 minUsdDeposit = 1000e18;

        
        uint256 protocolBalance = wethToken.balanceOf(address(lend));
        if (protocolBalance == 0) return;

        uint256 usdValue = oracle.calculateTokenWorthInUsd(address(wethToken), protocolBalance);
        
        assertTrue(
            usdValue >= minUsdDeposit
        );

    }
    function invariant_MinDepositRegardlessOfUsdcPrice() public {
        uint256 minUsdDeposit = 1000e18;

        
        uint256 protocolBalance = usdcToken.balanceOf(address(lend));
        if (protocolBalance == 0) return;

        uint256 usdValue = oracle.calculateTokenWorthInUsd(address(usdcToken), protocolBalance);
        
        assertTrue(
            usdValue >= minUsdDeposit
        );

    }

    function invariant_WethBoxMustBe20Lenders() public{

        bytes32 id = lend.idHolder(address(wethToken));
        if(id == bytes32(0)) return;

        uint256 boxNumber = lend.getLengthOfBox(address(wethToken), id);

        console2.log("BoxNumber: ", boxNumber);

        assertTrue(boxNumber <= 20);

    }



}