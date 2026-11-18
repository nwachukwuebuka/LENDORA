// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

///////////////////////////////////////////////////////
///    IMPORTS
///////////////////////////////////////////////////////
import {PriceFeedOracle} from "src/PriceFeedOracle.sol";
import {ERC20Mock} from "test/mocks/ERC20Mock.sol";
import {MockV3Aggregator} from "test/mocks/MockV3Aggregator.sol";
import {Borrowing} from "src/Borrowing.sol";
import {Lending} from "src/Lending.sol";
import {helperFunctionsTest} from "./helperFunctionsTest.sol";

import {LendingHandler} from "../invariants/handlers/LendingHandler.sol";

abstract contract LendingSetUp is helperFunctionsTest {
    ///////////////////////////////////////////////////////
    ///    VARIABLES
    ///////////////////////////////////////////////////////
    PriceFeedOracle oracle;
    LendingHandler handler;
    MockV3Aggregator ethPriceFeed;
    MockV3Aggregator usdcPriceFeed;

    function setUp() public virtual {
        wethToken = new ERC20Mock("WethToken", "WETH", 18);
        usdcToken = new ERC20Mock("UsdcToken", "USDC", 6);

        ethPriceFeed = new MockV3Aggregator(8, 2000e8);
        usdcPriceFeed = new MockV3Aggregator(8, 1e8);

        oracle =
            new PriceFeedOracle(address(usdcToken), address(usdcPriceFeed), address(wethToken), address(ethPriceFeed));

        lend = new Lending(address(oracle));
        borrow = new Borrowing(address(lend), address(oracle));
        lend.setBorrowingContract(address(borrow));

        alice = makeAddr("alice");
        bob = makeAddr("bob");

        // invaraints
        handler = new LendingHandler(
            address(oracle), address(wethToken), address(usdcToken), ethPriceFeed, usdcPriceFeed, lend, alice
        );
        targetContract(address(handler));
    }
}
