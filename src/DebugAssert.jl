module DebugAssert

using Preferences

export @debug_assert

const ENABLED = @load_preference("enabled", false)

if ENABLED
    var"@debug_assert" = var"@assert"
else
    macro debug_assert(args...)
        return nothing
    end
end

end
