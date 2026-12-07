# Understanding `cong` in the proof of `+-assoc`

```agda
module CongExplanation where

import Relation.Binary.PropositionalEquality as Eq
open Eq using (_≡_; refl; sym)
open Eq.≡-Reasoning using (begin_; step-≡-∣; step-≡-⟩; _∎)
open import Data.Nat using (ℕ; zero; suc; _+_)
```

The chapter packs a lot into "`cong suc` prefaces `suc` to each side." Here is the same idea taken one step at a time.

## 1. What `cong` is

`cong` is an ordinary Agda function. The standard library defines it, and the Equality chapter defines it again like this. (This file doesn't import the library's `cong`, so the definition below is the one used in the rest of the file.)

```agda
cong : ∀ {A B : Set} (f : A → B) {x y : A}
  → x ≡ y
  → f x ≡ f y
cong f refl = refl
```

Read the type as: "give me a function `f` and a proof that `x ≡ y`, and I'll give you back a proof that `f x ≡ f y`." In other words, applying the same function to equal things gives equal results. People sometimes call this "equals in, equals out."

The definition is a single line. The only proof of `x ≡ y` is `refl`, and matching on `refl` tells Agda that `x` and `y` are the same term. Then `f x` and `f y` are the same term too, so `refl` proves `f x ≡ f y`.

## 2. Why the proof needs it

Here is the proof of `+-assoc` from the Induction chapter:

```agda
+-assoc : ∀ (m n p : ℕ) → (m + n) + p ≡ m + (n + p)
+-assoc zero n p =
  begin
    (zero + n) + p
  ≡⟨⟩
    n + p
  ≡⟨⟩
    zero + (n + p)
  ∎
+-assoc (suc m) n p =
  begin
    (suc m + n) + p
  ≡⟨⟩
    suc (m + n) + p
  ≡⟨⟩
    suc ((m + n) + p)
  ≡⟨ cong suc (+-assoc m n p) ⟩
    suc (m + (n + p))
  ≡⟨⟩
    suc m + (n + p)
  ∎
```

In the inductive case, Agda can get from the top line to `suc ((m + n) + p)` just by computing with the definition of `_+_`. That's why those steps use the empty justification `≡⟨⟩`. It can also work up from the bottom line to `suc (m + (n + p))` the same way. That leaves one gap in the middle:

```text
suc ((m + n) + p)  ≡  suc (m + (n + p))      -- the step we must justify
```

Computation can't close this gap. `m` is a variable, not `zero` or `suc` of something, so neither rule of `_+_` applies to `(m + n) + p`, and Agda is stuck. We need a real proof.

## 3. The pieces that fill the gap

- **The induction hypothesis:** `+-assoc m n p` is a recursive call on the smaller number `m`. Its type is

  ```text
  +-assoc m n p : (m + n) + p ≡ m + (n + p)
  ```

  That's almost what we need, but without the `suc` on each side.

- **`cong` adds the `suc`.** Give `cong` these arguments:
  - `f = suc`
  - `x = (m + n) + p`
  - `y = m + (n + p)`
  - the proof of `x ≡ y` is `+-assoc m n p`

  Plugging these into `cong`'s type gives:

  ```text
  cong suc (+-assoc m n p) : suc ((m + n) + p) ≡ suc (m + (n + p))
  ```

  That's exactly the step we needed. (Agda works out `x` and `y` by itself from the type of `+-assoc m n p`, which is why they're in curly braces in `cong`'s type.)

You can see the same step on its own, with nothing else around it:

```agda
assoc-step : ∀ (m n p : ℕ) → suc ((m + n) + p) ≡ suc (m + (n + p))
assoc-step m n p = cong suc (+-assoc m n p)
```

## 4. An analogy

On paper you'd write: "By the induction hypothesis, `(m + n) + p = m + (n + p)`, so `suc ((m + n) + p) = suc (m + (n + p))`." That "so" quietly replaces something with an equal thing inside a bigger expression. Agda won't let you do that silently, and `cong` is how you say it out loud. The function you pass to it describes the surrounding context, the expression with a hole where the equal parts go:

- `cong suc`: the context is `suc [hole]`.
- `cong (_+ q)`: the context is `[hole] + q`.

The second one comes from the proof of `+-rearrange` later in the chapter:

```agda
+-rearrange : ∀ (m n p q : ℕ) → (m + n) + (p + q) ≡ m + (n + p) + q
+-rearrange m n p q =
  begin
    (m + n) + (p + q)
  ≡⟨ sym (+-assoc (m + n) p q) ⟩
    ((m + n) + p) + q
  ≡⟨ cong (_+ q) (+-assoc m n p) ⟩
    (m + (n + p)) + q
  ∎
```

Here `+-assoc m n p` proves `(m + n) + p ≡ m + (n + p)`, and `cong (_+ q)` adds `+ q` to both sides.

## 5. Try it yourself

In this file, replace the justification in `+-assoc` with a hole:

```text
  ≡⟨ ? ⟩
```

Load the file with `C-c C-l`, put the cursor in the hole, and press `C-c C-,`. Agda will show the goal `suc ((m + n) + p) ≡ suc (m + (n + p))`. Then type `+-assoc m n p` into the hole and press `C-c C-.` to compare the goal with that term's type. The only difference is the missing `suc` on each side, and that's the gap `cong suc` fills.
