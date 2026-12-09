# Lambda Calculus in Lean — shallow embedding

Lambda terms are plain Lean functions; Lean does the beta-reduction.

## Contents (`LambdaShallow.lean`)
1. I, K, S combinators and their reduction rules (`rfl`), plus `S K K = I`
2. Church numerals: succ, add, mul, with `toNat` / `ofNat` converters
3. General theorems: `toNat_ofNat`, `add_ofNat`, `toNat_add` (by induction)
4. Church booleans: true, false, if, not

## Limitation
Lean is typed, so `x x` does not typecheck: Ω and the Y combinator cannot be
written with this approach. (A deep embedding, with terms as data, avoids this.)

## Build
    lake build

## AI usage
Written with Claude's help. (Edit this section to describe what you did
yourself, what you asked for, and what you changed.)
