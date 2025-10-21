/*
 *  Verification of MulWadUp for MathMasters
 */

methods {
    // function mathMastersSqrt(uint256) external returns uin256 envfree;
    // function uniSqrt(uint256) external returns uint256 envfree;
    function mathMastersTopHalf(uint256) external returns uint256 envfree;
    function solmateTopHalf(uint256) external returns uint256 envfree;
}

rule solmateTopHalfMatchesMathMasterstopHaf(uint256 x) {
    // require(z != 0xfffffe00000001);
    assert(mathMastersTopHalf(x) == solmateTopHalf(x));
}
// rule uniSqrtMatchesMathMastersSqrt(uint256 x) {
//     assert(mathMastersSqrt(x) == uniSqrt(x));
// }


