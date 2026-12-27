# DebugAssert

[![CI](https://github.com/PavelNovichkov/DebugAssert.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/PavelNovichkov/DebugAssert.jl/actions/workflows/CI.yml?query=branch%3Amain)

`@debug_assert` works like `@assert`, but is compiled away unless enabled. Use it to check internal invariants during development at no cost to users.

```julia
using DebugAssert

function midpoint(a, b)
    @debug_assert a <= b "expected a <= b, got $a > $b"
    return a + (b - a) / 2
end
```

## Installation

DebugAssert is not registered, so add it by URL:

```julia
using Pkg
Pkg.add(url="https://github.com/PavelNovichkov/DebugAssert.jl")
```

## Enabling

Debug asserts are off by default. To turn them on, put a `LocalPreferences.toml` next to the `Project.toml` of the active project:

```toml
[DebugAssert]
enabled = true
```

DebugAssert must be listed in that project's `[deps]` or `[extras]`, otherwise the preference is silently ignored.

In a package, commit this file: debug asserts are then on when you develop and test the package, and stay off for those who install it. If `test/` is not a [workspace](https://pkgdocs.julialang.org/v1/toml-files/#Workspaces) project of the package (workspaces need Julia 1.12), list DebugAssert in `test/Project.toml` too.
