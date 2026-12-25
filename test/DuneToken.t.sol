// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {DuneToken} from "../src/DuneToken.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

// The only two Foundry cheatcodes used by this test suite.
interface Vm {
    function prank(address sender) external;
    function expectRevert(bytes calldata reason) external;
}

contract DuneTokenTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address private constant TREASURY = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    address private constant SHOP = address(0xCAFE);
    uint256 private constant UNIT = 1e18;
    uint256 private constant SUPPLY = 1_000_000 * UNIT;

    DuneToken private token;

    function setUp() public {
        token = new DuneToken(TREASURY);
    }

    function testMetadata() public view {
        require(keccak256(bytes(token.name())) == keccak256("Dune Token"), "name");
        require(keccak256(bytes(token.symbol())) == keccak256("DUNE"), "symbol");
        require(token.decimals() == 18, "decimals");
    }

    function testTreasuryReceivesAllTokens() public view {
        require(token.totalSupply() == SUPPLY, "supply");
        require(token.balanceOf(TREASURY) == SUPPLY, "treasury");
        require(token.balanceOf(address(this)) == 0, "deployer received tokens");
    }

    function testZeroTreasuryReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidReceiver.selector, address(0)));
        new DuneToken(address(0));
    }

    function testTransfer25() public {
        vm.prank(TREASURY);
        require(token.transfer(BOB, 25 * UNIT), "transfer failed");
        require(token.balanceOf(BOB) == 25 * UNIT, "recipient");
        require(token.balanceOf(TREASURY) == 999_975 * UNIT, "sender");
        require(token.totalSupply() == SUPPLY, "supply changed");
    }

    function testInsufficientBalanceReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientBalance.selector, BOB, 0, UNIT));
        vm.prank(BOB);
        token.transfer(TREASURY, UNIT);
    }

    function testTransferToZeroReverts() public {
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InvalidReceiver.selector, address(0)));
        vm.prank(TREASURY);
        token.transfer(address(0), UNIT);
    }

    function testShopCanSpendPartOfAllowance() public {
        vm.prank(TREASURY);
        require(token.approve(SHOP, 10 * UNIT), "approval failed");
        vm.prank(SHOP);
        require(token.transferFrom(TREASURY, BOB, 4 * UNIT), "payment failed");
        require(token.allowance(TREASURY, SHOP) == 6 * UNIT, "allowance");
        require(token.balanceOf(BOB) == 4 * UNIT, "recipient");
        require(token.balanceOf(TREASURY) == SUPPLY - 4 * UNIT, "sender");
        require(token.balanceOf(SHOP) == 0, "shop balance");
    }

    function testOverspendRevertsWithoutChangingBalances() public {
        vm.prank(TREASURY);
        token.approve(SHOP, 10 * UNIT);
        vm.expectRevert(
            abi.encodeWithSelector(IERC20Errors.ERC20InsufficientAllowance.selector, SHOP, 10 * UNIT, 11 * UNIT)
        );
        vm.prank(SHOP);
        token.transferFrom(TREASURY, BOB, 11 * UNIT);
        require(token.allowance(TREASURY, SHOP) == 10 * UNIT, "allowance changed");
        require(token.balanceOf(TREASURY) == SUPPLY && token.balanceOf(BOB) == 0, "balances changed");
    }

    function testFuzzTransferPreservesSupply(uint256 seed) public {
        uint256 amount = seed % (SUPPLY + 1);
        vm.prank(TREASURY);
        token.transfer(BOB, amount);
        require(token.balanceOf(TREASURY) == SUPPLY - amount, "sender");
        require(token.balanceOf(BOB) == amount, "recipient");
        require(token.totalSupply() == SUPPLY, "supply changed");
    }
}
