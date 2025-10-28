//SPDX-License-Identifier: MIT


pragma solidity ^0.8.18;
import {Test} from "forge-std/Test.sol";
import {DeployDSC} from "../../script/DeployDSC.s.sol";
import {DecentralizedStableCoin} from "../../src/DecentralizedStableCoin.sol";
import {DSCEngine} from "../../src/DSCEngine.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {ERC20Mock} from "../mocks/ERC20Mock.sol";

contract DSCEngineTest is Test {
    DeployDSC deployer;
    DecentralizedStableCoin dsc;
    DSCEngine dsce;
    HelperConfig config;
    address ethUsdPriceFeed;
    address weth;

    address public user = makeAddr("user");
    uint256 public constant AMOUNT_COLLATERAL = 15e18;
    uint256 public constant STARTING_DSC_MINT = 100e18;
    uint256 public constant STARTING_ERC20_BALANCE = 20 ether;

    function setUp() public {
        deployer = new DeployDSC();
        (dsc, dsce, config) = deployer.run();
        (ethUsdPriceFeed, , weth, , ) = config.activeNetworkConfig();
        ERC20Mock(weth).mint(user, STARTING_ERC20_BALANCE);
    }

    //////////////////////////
    /// Price Tests ///
    //////////////////////////
    function testGetUsdValue() public view {
        uint256 ethAmount = 15e18;
        // 15e18 ETH * $2000/ETH = $30,000e18
        uint256 expectedUsd = 30_000e18;
        uint256 usdValue = dsce.getUsdValue(weth, ethAmount);
        assertEq(usdValue, expectedUsd);
    }

    //////////////////////////
    /// Deposit Collateral Tests ///
    //////////////////////////

    function testRevertsIfCollateralZero() public {
        vm.startPrank(user);
        ERC20Mock(weth).approve(address(dsce), 15e18);
        vm.expectRevert(DSCEngine.DSCEngine__NeedsMoreThanZero.selector);
        dsce.depositCollateral(address(weth), 0);
        vm.stopPrank();
    }
    function testDepositCollateralWorks() public {
    // 1️⃣ Pretend the user is sending the transaction
    vm.startPrank(user);

    // 2️⃣ Approve DSCEngine to spend user's WETH
    ERC20Mock(weth).approve(address(dsce), AMOUNT_COLLATERAL);

    // 3️⃣ Deposit collateral
    dsce.depositCollateral(weth, AMOUNT_COLLATERAL);

    // 4️⃣ Check internal mapping updated correctly
    uint256 deposited = dsce.getCollateralBalanceOfUser(user, weth);
    assertEq(deposited, AMOUNT_COLLATERAL);

    // 5️⃣ Optional: check event emitted
    // Foundry automatically logs events, but you can use `expectEmit` if you want strict checking
    // vm.expectEmit(true, true, false, true);
    // emit CollateralDeposited(user, weth, AMOUNT_COLLATERAL);

    // 6️⃣ Stop pretending to be the user
    vm.stopPrank();
}

}
