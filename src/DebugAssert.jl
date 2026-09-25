module DebugAssert

using Preferences

export @debug_assert

const ENABLED = @load_preference("enabled", false)

ENABLED isa Bool ||
    error("DebugAssert: preference `enabled` must be `true` or `false`, got $(repr(ENABLED))")

macro debug_assert(ex, msgs...)
    ENABLED || return nothing
    return esc(Expr(:macrocall, GlobalRef(Base, Symbol("@assert")), __source__, ex, msgs...))
end

end
