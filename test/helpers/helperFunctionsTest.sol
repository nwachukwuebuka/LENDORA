// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

///////////////////////////////////////////////////////
///    IMPORTS
///////////////////////////////////////////////////////
import{Test} from "forge-std/Test.sol";
import {Lending} from "src/Lending.sol";
import {Borrowing} from "src/Borrowing.sol";
import{IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {ERC20Mock} from "test/mocks/ERC20Mock.sol";

abstract contract helperFunctionsTest is Test{

    ///////////////////////////////////////////////////////
    ///    VARIABLES
    ///////////////////////////////////////////////////////
    Lending lend;
    Borrowing borrow;
    ERC20Mock wethToken;
    ERC20Mock usdcToken;

    address alice;
    address bob;


     ///////////////////////////////////////////////////////
    ///    HELPER FUNCTIONS
    ///////////////////////////////////////////////////////

    function helperUsdc20deposit() internal {
        uint256 amount = 2000e6;

        for (uint256 i = 0; i < 20; i++) {
            address lender = i == 0 ? alice : address(uint160(1 + i));
            usdcToken.mint(lender, amount);

            vm.startPrank(lender);
            IERC20(usdcToken).approve(address(lend), amount);
            lend.lend(amount, address(usdcToken));
            vm.stopPrank();
        }
    }

    function helperWeth20deposit() internal {
        uint256 amount = 1e18;

        for (uint256 i = 0; i < 20; i++) {
            address lender = i == 0 ? alice : address(uint160(1 + i));
            wethToken.mint(lender, amount);

            vm.startPrank(lender);
            IERC20(wethToken).approve(address(lend), amount);
            lend.lend(amount, address(wethToken));
            vm.stopPrank();
        }
    }

    function aliceLendWeth(uint256 amount) internal {
        wethToken.mint(alice, amount);

        vm.startPrank(alice);
        IERC20(address(wethToken)).approve(address(lend), amount);
        lend.lend(amount, address(wethToken));
        vm.stopPrank();
    }

    function aliceLendUsdc(uint256 amount) internal {
        usdcToken.mint(alice, amount);

        vm.startPrank(alice);
        IERC20(address(usdcToken)).approve(address(lend), amount);
        lend.lend(amount, address(usdcToken));
        vm.stopPrank();
    }
}


