// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

///////////////////////////////////////////////////////
///    IMPORTS
///////////////////////////////////////////////////////
import {helperFunctionsTest} from "../../helpers/helperFunctionsTest.sol";
import {PriceFeedOracle} from "src/PriceFeedOracle.sol";
import {MockV3Aggregator} from "../../mocks/MockV3Aggregator.sol";
import {Lending} from "src/Lending.sol";
import {ERC20Mock} from "../../mocks/ERC20Mock.sol";
import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";

contract LendingHandler is helperFunctionsTest {
    ///////////////////////////////////////////////////////
    ///    VARIABLES
    ///////////////////////////////////////////////////////
    PriceFeedOracle oracle;
    MockV3Aggregator ethPriceFeed;
    MockV3Aggregator usdcPriceFeed;
    uint256 public totalWethWithdrawn;
    uint256 public totalWethDeposited;

    constructor(
        address _oracle,
        address _wethToken,
        address _usdcToken,
        MockV3Aggregator _ethPriceFeed,
        MockV3Aggregator _usdcPriceFeed,
        Lending _lend,
        address _alice
    ) {
        oracle = PriceFeedOracle(_oracle);
        wethToken = ERC20Mock(_wethToken);
        usdcToken = ERC20Mock(_usdcToken);
        ethPriceFeed = _ethPriceFeed;
        usdcPriceFeed = _usdcPriceFeed;
        lend = _lend;
        alice = _alice;
    }

    function wethWorth(uint96 price) external {
        if (price < 1000e8) return;

        ethPriceFeed.updateAnswer(int256(uint256(price)));
    }

    function LendWeth(uint256 amount) external {
        amount = bound(amount, 5e17, 100_000e18);

        aliceLendWeth(amount);
        totalWethDeposited += amount;
    }

    function LendUsdc(uint256 amount) external {
        amount = bound(amount, 1000e6, 100_000e6);

        aliceLendUsdc(amount);
    }

    function LenderUsdc20(uint256 amount) external {
        helperUsdc20deposit();
    }

    function withDrawWeth(uint256 amount) external {
        amount = bound(amount, 1, 3e17);

        vm.prank(alice);
        lend.withdraw(address(wethToken), amount);
    }
}
