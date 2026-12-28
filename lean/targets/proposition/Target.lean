import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Finset.Card

open scoped Classical

abbrev GanglGrid (n : ℕ) := Fin (n + 1) → Fin (n + 1) → Fin (n + 1)

abbrev GanglArray := ℕ → ℕ → ℕ

def ganglEntry {n : ℕ} (a : GanglGrid n) : GanglArray :=
  fun i j =>
    if hi : i < n + 1 then
      if hj : j < n + 1 then (a ⟨i, hi⟩ ⟨j, hj⟩).val else 0
    else 0

def ganglMagog {n : ℕ} (a : GanglGrid n) : Prop :=
  let x := ganglEntry a
  ∀ i j : ℕ, 1 ≤ j → j ≤ i → i ≤ n →
    1 ≤ x i j ∧ x i j ≤ j ∧
      (i < n → x (i + 1) j ≤ x i j ∧ x i j ≤ x (i + 1) (j + 1))

def ganglReflect (x : GanglArray) (k : ℕ) : GanglArray :=
  fun i j =>
    if i = k ∧ 1 ≤ j ∧ j ≤ k then
      let a := x (k + 1) j
      let b := x (k + 1) (j + 1)
      let lo := if 1 < j then max a (x (k - 1) (j - 1)) else a
      let hi := if j < k then min b (x (k - 1) j) else b
      lo + hi - x k j
    else x i j

def ganglEvacuate (n : ℕ) (x : GanglArray) : GanglArray :=
  (List.range (n - 1)).reverse.foldl
    (fun y t => (List.range (t + 1)).foldl (fun z k => ganglReflect z (k + 1)) y) x

def ganglMagogCut (n k d : ℕ) (x : GanglArray) : GanglArray :=
  fun i j =>
    if 1 ≤ j ∧ j ≤ i ∧ i ≤ n ∧ i + 1 ≤ j + k ∧ n + i + 1 ≤ 2 * j + d
    then x i j else 0

def ganglGOGAmCut (n k l : ℕ) (x : GanglArray) : GanglArray :=
  fun i j =>
    if 1 ≤ j ∧ j ≤ i ∧ i ≤ n ∧ j ≤ k ∧ i + l + 1 < n + j
    then x i j else 0

def wishpool_target_prop : Prop :=
  ∀ n l r : ℕ, 1 ≤ l → l + 2 ≤ n → n < r + 2 → r + 3 ≤ 2 * n →
    l + r + 2 < 2 * n → n + l < r + 3 →
    let k := r + 2 - n
    let full := Finset.univ.filter (ganglMagog (n := n))
    (full.image (fun a => ganglMagogCut n k (r - l) (ganglEntry a))).card =
      (full.image (fun a => ganglGOGAmCut n k l (ganglEvacuate n (ganglEntry a)))).card
