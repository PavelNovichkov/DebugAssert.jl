using DebugAssert
using Test

@testset "disabled" begin
    @test @macroexpand(@debug_assert 1 == 2) === nothing
    @test @debug_assert(error("condition evaluated")) === nothing
    @test @debug_assert(false, error("message evaluated")) === nothing
    @test_throws MethodError macroexpand(@__MODULE__, :(@debug_assert))
end
