using DebugAssert
using Test

@testset "disabled" begin
    @test @debug_assert(error("condition evaluated")) === nothing
    @test @debug_assert(false, error("message evaluated")) === nothing
    @test_throws MethodError macroexpand(@__MODULE__, :(@debug_assert))
end
