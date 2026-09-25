using DebugAssert
using Test

@testset "$(only(ARGS))" begin
    @test @debug_assert(error("condition evaluated")) === nothing
    @test @debug_assert(false, error("message evaluated")) === nothing
    # Like `@assert`, a call without a condition fails to expand.
    @test_throws MethodError @macroexpand @debug_assert
end
