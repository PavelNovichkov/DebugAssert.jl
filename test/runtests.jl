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

"""
    test_with_preferences(script, preferences)

Run the test set in `script` with `preferences`, which also name the test set.
"""
function test_with_preferences(script, preferences)
    cmd = julia_with_preferences(preferences, `$(joinpath(@__DIR__, script)) $preferences`)
    success(pipeline(cmd; stdout, stderr)) || error("$script failed with $preferences")
end

test_with_preferences("enabled.jl", "enabled = true")
test_with_preferences("disabled.jl", "enabled = false")
# Unset, even if a preference further down the load path sets it.
test_with_preferences("disabled.jl", "__clear__ = [\"enabled\"]")

@testset "enabled = \"yes\"" begin
    errors = IOBuffer()
    cmd = julia_with_preferences("enabled = \"yes\"", `-e "using DebugAssert"`)
    @test !success(pipeline(cmd; stderr = errors))
    @test contains(String(take!(errors)), "preference `enabled` must be `true` or `false`, got \"yes\"")
end
