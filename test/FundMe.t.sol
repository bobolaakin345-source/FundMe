// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol";

contract FundMeTest is Test {
    MockV3Aggregator public mockPriceFeed;
    FundMe public fundMe;
    receive() external payable {}

    function setUp() public {
        mockPriceFeed = new MockV3Aggregator(2000 * 1e8);
        fundMe = new FundMe(address(mockPriceFeed));
    }

    function testOwnerIsSetCorrectly() public view {
        assertEq(fundMe.owner(), address(this));
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.deal(address(1), 1 ether);

        vm.expectRevert(bytes("You need to spend more ETH!"));

        vm.prank(address(1));

        fundMe.fund{value: 1e15}();
    }

    function testSuccessfulFundingUpdatesDataStructures() public {
        vm.deal(address(1), 1 ether);

        vm.prank(address(1));

        fundMe.fund{value: 1e18}();

        uint256 amountFunded = fundMe.addressToAmountFunded(address(1));

        assertEq(amountFunded, 1e18);
        assertEq(address(fundMe).balance, 1 ether);
    }

    function testMultipleFundersCanFund() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(2), 2 ether);
        fundMe.fund{value: 2 ether}();

        assertEq(fundMe.addressToAmountFunded(address(1)), 1 ether);
        assertEq(fundMe.addressToAmountFunded(address(2)), 2 ether);
        assertEq(address(fundMe).balance, 3 ether);
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(address(1));
        vm.expectRevert(bytes("Only owner can withdraw"));

        fundMe.withdraw();
    }

    function testOwnerCanWithdraw() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        uint256 initialOwnerBalance = address(this).balance;
        uint256 initialContractBalance = address(fundMe).balance;

        fundMe.withdraw();

        uint256 finalOwnerBalance = address(this).balance;
        uint256 finalContractBalance = address(fundMe).balance;

        assertEq(finalContractBalance, 0);
        assertEq(finalOwnerBalance, initialOwnerBalance + initialContractBalance);
    }

    function testWithdrawResetsFundersData() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(2), 2 ether);
        fundMe.fund{value: 2 ether}();

        fundMe.withdraw();

        assertEq(fundMe.addressToAmountFunded(address(1)), 0);
        assertEq(fundMe.addressToAmountFunded(address(2)), 0);
        assertEq(fundMe.getFundersLength(), 0);
    }

    function testCannotWithdrawTwice() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        fundMe.withdraw();

        vm.expectRevert(bytes("No funds to withdraw"));
        fundMe.withdraw();
    }

    function testFunderCanFundAgainAfterWithdrawal() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        fundMe.withdraw();

        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        assertEq(fundMe.addressToAmountFunded(address(1)), 1 ether);
        assertEq(fundMe.getFundersLength(), 1);
    }

    function testCheaperWithdraw() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(2), 2 ether);
        fundMe.fund{value: 2 ether}();

        uint256 initialOwnerBalance = address(this).balance;
        uint256 initialContractBalance = address(fundMe).balance;

        fundMe.cheaperWithdraw();

        uint256 finalOwnerBalance = address(this).balance;
        uint256 finalContractBalance = address(fundMe).balance;

        assertEq(finalContractBalance, 0);
        assertEq(finalOwnerBalance, initialOwnerBalance + initialContractBalance);
        assertEq(fundMe.addressToAmountFunded(address(1)), 0);
        assertEq(fundMe.addressToAmountFunded(address(2)), 0);
        assertEq(fundMe.getFundersLength(), 0);
    }

    function testWithdrawGasComparison() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(2), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(3), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(4), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(5), 1 ether);
        fundMe.fund{value: 1 ether}();

        uint256 gasStart = gasleft();
        fundMe.withdraw();
        uint256 gasUsedWithdraw = gasStart - gasleft();

        emit log_named_uint("Gas used for withdraw():", gasUsedWithdraw);
    }

    function testCheaperWithdrawGasComparison() public {
        hoax(address(1), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(2), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(3), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(4), 1 ether);
        fundMe.fund{value: 1 ether}();

        hoax(address(5), 1 ether);
        fundMe.fund{value: 1 ether}();

        uint256 gasStart = gasleft();
        fundMe.cheaperWithdraw();
        uint256 gasUsedCheaperWithdraw = gasStart - gasleft();

        emit log_named_uint("Gas used for cheaperWithdraw():", gasUsedCheaperWithdraw);
    }
}

