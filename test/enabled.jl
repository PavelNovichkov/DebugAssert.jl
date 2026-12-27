using DebugAssert
using Test

@testset "$(only(ARGS))" begin
    @test @debug_assert(true) === nothing
    @test_throws AssertionError("1 == 2") @debug_assert 1 == 2
    x = -1
    @test_throws AssertionError("x = -1 is not positive") @debug_assert x > 0 "x = $x is not positive"
    # Like `@assert`, a call without a condition fails to expand.
    @test_throws MethodError @macroexpand @debug_assert
end
