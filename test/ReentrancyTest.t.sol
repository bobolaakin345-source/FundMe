// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/attacker/Attack.sol";
import "../src/vulnerable/VulnerableVault.sol";
import "../src/SafeVault.sol";

contract ReentrancyTest is Test {
    VulnerableVault public vulnerableVault;
    SafeVault public safeVault;
    Attack public attack;
    Attack public attackSafe;

    function setUp() public {
        vulnerableVault = new VulnerableVault();
        safeVault = new SafeVault();
        attack = new Attack(address(vulnerableVault));
        attackSafe = new Attack(address(safeVault));
        vm.deal(address(this), 10 ether);
    }

    function testExploitDrainsVulnerableVault() public {
        vulnerableVault.deposit{value: 5 ether}();
        attack.attack{value: 1 ether}();
        assertEq(address(vulnerableVault).balance, 0);
        assertEq(address(attack).balance, 6 ether);
    }

    function testSafeVaultBlocksReentrancy() public {
        safeVault.deposit{value: 5 ether}();
        vm.expectRevert("Transfer failed");
        attackSafe.attack{value: 1 ether}();
        assertEq(address(safeVault).balance, 5 ether);
        assertEq(address(attackSafe).balance, 0);
    }
}
