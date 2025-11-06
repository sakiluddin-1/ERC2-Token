// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";

contract OurTokenTest is Test {
    OurToken public ourToken;
    DeployOurToken public deployer;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    uint256 public constant STARTING_BALANCE = 100 ether;

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        vm.prank(msg.sender);
        ourToken.transfer(bob,  STARTING_BALANCE);
    }

    function testBobBalance() public {
        assertEq(STARTING_BALANCE, ourToken.balanceOf(bob));
    }

    function testAllowancesWorks() public {
        uint256 initialAllowance = 1000;

        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        uint256 transferAmount = 500;

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.allowance(bob, alice), initialAllowance - transferAmount);
    }

    function testTransfer() public {
    uint256 transferAmount = 10 ether;

    vm.prank(bob);
    ourToken.transfer(alice, transferAmount);

    assertEq(ourToken.balanceOf(alice), transferAmount);
    assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);
}

function testBalanceAfterTransfer() public {
    uint256 amount1 = 20 ether;
    uint256 amount2 = 5 ether;

    vm.prank(bob);
    ourToken.transfer(alice, amount1);

    vm.prank(alice);
    ourToken.transfer(bob, amount2);

    uint256 expectedAliceBalance = amount1 - amount2;
    uint256 expectedBobBalance = STARTING_BALANCE - amount1 + amount2;

    assertEq(ourToken.balanceOf(alice), expectedAliceBalance);
    assertEq(ourToken.balanceOf(bob), expectedBobBalance);
}

function testTransferFrom() public {
    uint256 initialAllowance = 50 ether;
    uint256 transferAmount = 20 ether;

    vm.prank(bob);
    ourToken.approve(alice, initialAllowance);

    vm.prank(alice);
    ourToken.transferFrom(bob, alice, transferAmount);

    assertEq(ourToken.balanceOf(alice), transferAmount);
    assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);

    assertEq(ourToken.allowance(bob, alice), initialAllowance - transferAmount);
}

}