// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity ^0.8.3;

import {Base_Test, console2} from "./Base_Test.t.sol";
import {MathMasters} from "src/MathMasters.sol";
import { CompactCodeBase } from "src/CompactCodeBase.sol";

contract MathMastersTest is Base_Test {
    function testMulWad() public {
        assertEq(MathMasters.mulWad(2.5e18, 0.5e18), 1.25e18);
        assertEq(MathMasters.mulWad(3e18, 1e18), 3e18);
        assertEq(MathMasters.mulWad(369, 271), 0);
    }

    // function testMulRevert() public {
    //     vm.expectRevert(MathMasters.MathMasters__MulWadFailed.selector);
    //     MathMasters.mulWad(type(uint256).max, type(uint256).max);
    // }

    function testMulWadFuzz(uint256 x, uint256 y) public pure {
        // Ignore cases where x * y overflows.
        unchecked {
            if (x != 0 && (x * y) / x != y) return;
        }
        assert(MathMasters.mulWad(x, y) == (x * y) / 1e18);
    }

    function testMulWadUp() public {
        assertEq(MathMasters.mulWadUp(2.5e18, 0.5e18), 1.25e18);
        assertEq(MathMasters.mulWadUp(3e18, 1e18), 3e18);
        assertEq(MathMasters.mulWadUp(369, 271), 1);
    }

    function testMulWadUpUnit() public {
        uint256 x = 1176794358664842797654;
        uint256 y = 1044706062864668407676;
        uint256 result = MathMasters.mulWadUp(x, y);
        uint256 resultDown = MathMasters.mulWad(x, y);
        // 1.2294042e42
        // 12294042_01242100401256048 <- if isZeroがあることによって誤った計算に
        // 1229404201242100401255003 <- if isZero削除後
        // 1229404201242100401255002
        // 12294042_01242100401256048 != 12294042_01242100401255003
        console2.log(result);
        console2.log(resultDown);

    }

    function testMulWadUpFuzz(uint256 x, uint256 y) public {
        // We want to skip the case where x * y would overflow.
        // Since Solidity 0.8.0 checks for overflows by default,
        // we cannot just multiply x and y as this could revert.
        // Instead, we can ensure x or y is 0, or
        // that y is less than or equal to the maximum uint256 value divided by x
        if (x == 0 || y == 0 || y <= type(uint256).max / x) {
            uint256 result = MathMasters.mulWadUp(x, y);
            uint256 expected = x * y == 0 ? 0 : (x * y - 1) / 1e18 + 1;
            assertEq(result, expected);
        }
        // If the conditions for x and y are such that x * y would overflow,
        // this function will simply not perform the assertion.
        // In a testing context, you might want to handle this case differently,
        // depending on whether you want to consider such an overflow case as passing or failing.
    }

    // halmos --function check_testMulWadFuzz
    function check_testMulWadFuzz(uint256 x, uint256 y) public pure {
        if (x == 0 || y == 0 || y <= type(uint256).max / x) {
            uint256 result = MathMasters.mulWadUp(x, y);
            uint256 expected = x * y == 0 ? 0 : (x * y - 1) / 1e18 + 1;
            assert(result == expected);
        }
    }

    function testSqrt() public {
        assertEq(MathMasters.sqrt(0), 0);
        assertEq(MathMasters.sqrt(1), 1);
        assertEq(MathMasters.sqrt(2704), 52);
        assertEq(MathMasters.sqrt(110889), 333);
        assertEq(MathMasters.sqrt(32239684), 5678);
        assertEq(MathMasters.sqrt(type(uint256).max), 340282366920938463463374607431768211455);
    }

    //halmos --function testSqrtFuzzUni  --loop 1000 -> path explosinonを起こして実行が終わらない
    function testSqrtFuzzUni(uint256 x) public pure {
        assert(MathMasters.sqrt(x) == uniSqrt(x));
    }

    function testSqrtFuzzSolmate(uint256 x) public pure {
        assert(MathMasters.sqrt(x) == solmateSqrt(x));
    }

    function testSqrtWithCertoraEdgeCase() public pure {
        uint256 x = 0xfffffe00000001;
        assert(MathMasters.sqrt(x) == solmateSqrt(x));
    }

    function testCompactFuzz(uint256 x) public {
        CompactCodeBase cc = new CompactCodeBase();
        assertEq(cc.mathMastersTopHalf(x), cc.solmateTopHalf(x));
    }

    function testCompactFuzz(uint256 x) public {
        uint256 x = 0xfffffe00000001;
        CompactCodeBase cc = new CompactCodeBase();
        assertEq(cc.mathMastersTopHalf(x), cc.solmateTopHalf(x));
    }

}
