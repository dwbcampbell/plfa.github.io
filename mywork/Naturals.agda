module Naturals  where

open import Data.Nat using (ℕ; zero; suc; _+_)

-- Exercise 1

seven : ℕ
seven = suc (suc (suc (suc (suc (suc (suc zero))))))

eight : ℕ
eight = 8