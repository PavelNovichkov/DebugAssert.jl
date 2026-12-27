module DebugAssert

using Preferences: @load_preference

export @debug_assert

const ENABLED = @load_preference("enabled", false)

ENABLED isa Bool ||
    error("DebugAssert: preference `enabled` must be `true` or `false`, got $(repr(ENABLED))")

"""
    @debug_assert cond [text]

Like `@assert`, but compiled away unless DebugAssert is enabled.

Enable it with a compile-time preference, e.g. in the `LocalPreferences.toml`
of the active project:

```toml
[DebugAssert]
enabled = true
```

Changing the preference recompiles DebugAssert and every package that uses it.
"""
macro debug_assert(ex, msgs...)
    ENABLED || return nothing
    return esc(Expr(:macrocall, GlobalRef(Base, Symbol("@assert")), __source__, ex, msgs...))
end

end
