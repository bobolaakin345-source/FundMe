// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";

contract FundMe {
    using PriceConverter for uint256;

    AggregatorV3Interface private priceFeed;

    address public owner;

    mapping(address => uint256) public addressToAmountFunded;
    address[] public funders;

    constructor(address priceFeedAddress) {
        priceFeed = AggregatorV3Interface(priceFeedAddress);
        owner = msg.sender;
    }

    function fund() public payable {
        require(msg.value.getConversionRate(priceFeed) >= 5 * 1e18, "You need to spend more ETH!");

        if (addressToAmountFunded[msg.sender] == 0) {
            funders.push(msg.sender);
        }

        addressToAmountFunded[msg.sender] += msg.value;
    }

    function withdraw() public {
        require(msg.sender == owner, "Only owner can withdraw");
        require(address(this).balance > 0, "No funds to withdraw");

        for (uint256 i = 0; i < funders.length; i++) {
            addressToAmountFunded[funders[i]] = 0;
        }
        funders = new address[](0);

        (bool success,) = payable(owner).call{value: address(this).balance}("");
        require(success, "Withdraw failed");
    }

    function cheaperWithdraw() public {
        require(msg.sender == owner, "Only owner can withdraw");
        require(address(this).balance > 0, "No funds to withdraw");

        address[] memory fundersMemory = funders;

        for (uint256 i = 0; i < fundersMemory.length; i++) {
            addressToAmountFunded[fundersMemory[i]] = 0;
        }
        funders = new address[](0);

        (bool success,) = payable(owner).call{value: address(this).balance}("");
        require(success, "Withdraw failed");
    }

    function getFundersLength() public view returns (uint256) {
        return funders.length;
    }
}

