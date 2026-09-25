module DebugAssert

using Preferences

export @debug_assert

const ENABLED = @load_preference("enabled", false)

macro debug_assert(ex, msgs...)
    ENABLED || return nothing
    return esc(Expr(:macrocall, GlobalRef(Base, Symbol("@assert")), __source__, ex, msgs...))
end

end
