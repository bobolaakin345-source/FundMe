// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol";

contract FundMeTest is Test {
    MockV3Aggregator public mockPriceFeed;
    FundMe public fundMe;

    function setUp() public {
        mockPriceFeed = new MockV3Aggregator(2000 * 1e8);
        fundMe = new FundMe(address(mockPriceFeed));
    }

    function testOwnerIsSetCorrectly() public {
        assertEq(fundMe.owner(), address(this));
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.deal(address(1), 1 ether);

        vm.expectRevert(bytes("You need to spend more ETH!"));

        vm.prank(address(1));

        fundMe.fund{value: 1e15}();
    }
}
