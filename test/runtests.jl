using Test

const DEBUG_ASSERT_UUID = Base.identify_package("DebugAssert").uuid

"""
    julia_with_preferences(preferences, args)

Command running a fresh Julia process with `args`, where `preferences` (the
body of a `[DebugAssert]` TOML table) override those found in the load path.
"""
function julia_with_preferences(preferences, args)
    env = mktempdir()
    write(joinpath(env, "Project.toml"), "[extras]\nDebugAssert = \"$DEBUG_ASSERT_UUID\"\n")
    write(joinpath(env, "LocalPreferences.toml"), "[DebugAssert]\n$preferences\n")
    load_path = join([env; Base.load_path()], Sys.iswindows() ? ';' : ':')
    return addenv(`$(Base.julia_cmd()) --startup-file=no $args`, "JULIA_LOAD_PATH" => load_path)
end

script(name) = joinpath(@__DIR__, name)

"Run `cmd`, showing its output, and return whether it succeeded."
succeeds(cmd) = success(pipeline(cmd; stdout, stderr))

@testset "DebugAssert" begin
    @test succeeds(julia_with_preferences("enabled = true", script("enabled.jl")))
    @test succeeds(julia_with_preferences("enabled = false", script("disabled.jl")))
    # Unset, even if a preference further down the load path sets it.
    @test succeeds(julia_with_preferences("__clear__ = [\"enabled\"]", script("disabled.jl")))

    @testset "invalid preference" begin
        errors = IOBuffer()
        cmd = julia_with_preferences("enabled = \"yes\"", `-e "using DebugAssert"`)
        @test !success(pipeline(cmd; stderr = errors))
        @test contains(String(take!(errors)), "preference `enabled` must be `true` or `false`, got \"yes\"")
    end
end
