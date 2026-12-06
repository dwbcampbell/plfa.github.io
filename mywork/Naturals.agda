module Naturals  where

open import Data.Nat using (ℕ; zero; suc; _+_; _*_)
import Relation.Binary.PropositionalEquality as Eq
open Eq using (_≡_; refl)
open Eq.≡-Reasoning using (begin_; step-≡-∣; _∎)

-- 1 Exercise seven (practice)

seven : ℕ
seven = suc (suc (suc (suc (suc (suc (suc zero))))))

eight : ℕ
eight = 8

-- 2 Exercise +-example (practice)

_ : 1 + 1 ≡ 2
_ = 
    begin
    1 + 1
    ≡⟨⟩
    suc (0 + 1)
    ≡⟨⟩
    suc 1
    ≡⟨⟩
    2
    ∎

-- 3 Exercise *-example (practice)
-- Compute 3 * 4

_ : 3 * 4 ≡ 12
_ =
    begin
    3 * 4
    ≡⟨⟩
    4 + (2 * 4)
    ≡⟨⟩
    4 + (4 + (1 * 4))
    ≡⟨⟩
    4 + (4 + (4 + (0 * 4)))
    ≡⟨⟩
    4 + (4 + (4 + 0))
    ≡⟨⟩
    4 + (4 + 4)
    ≡⟨⟩
    12
    ∎

-- 4 Exercise _^_ (recommended)

_^_ : ℕ → ℕ → ℕ
m ^ 0        =  1
m ^ suc n  =  m * (m ^ n)

_ : 2 ^ 3 ≡ 8
_ =
    begin
    2 ^ 3
    ≡⟨⟩
    2 * ( 2 ^ 2)
    ≡⟨⟩
    2 * ( 2 * (2 ^ 1))
    ≡⟨⟩
    2 * ( 2 * (2 * (2 ^ 0)))
    ≡⟨⟩
    2 * ( 2 * (2 * 1))
    ≡⟨⟩
    8
    ∎

-- Monus

_∸_ : ℕ → ℕ → ℕ
m     ∸ zero   =  m
zero  ∸ suc n  =  zero
suc m ∸ suc n  =  m ∸ n

-- 5 Exercise ∸-example₁ and ∸-example₂ (recommended)
-- Compute 5 ∸ 3 and 3 ∸ 5

_ : 5 ∸ 3 ≡ 2
_ =
    begin
    5 ∸ 3
    ≡⟨⟩
    4 ∸ 2
    ≡⟨⟩
    3 ∸ 1
    ≡⟨⟩
    2 ∸ 0
    ≡⟨⟩
    2
    ∎

_ : 3 ∸ 5 ≡ 0
_ =
    begin
    3 ∸ 5
    ≡⟨⟩
    2 ∸ 4
    ≡⟨⟩
    1 ∸ 3
    ≡⟨⟩
    0 ∸ 2
    ≡⟨⟩
    0
    ∎

-- 6 Exercise Bin (stretch)
    

-- Scratch

f : ℕ → ℕ → ℕ
f zero y = y
f (suc x) y = suc (f x y)