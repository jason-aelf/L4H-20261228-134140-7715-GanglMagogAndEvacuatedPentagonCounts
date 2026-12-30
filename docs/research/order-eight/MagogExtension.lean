-- SPDX-License-Identifier: Apache-2.0
import Lean

namespace GanglMagogExtension

abbrev Grid := Nat → Nat → Nat

def Cell (n i j : Nat) : Prop := 1 ≤ j ∧ j ≤ i ∧ i ≤ n

instance (n i j : Nat) : Decidable (Cell n i j) := by
  unfold Cell
  infer_instance

def Retained (n width slope i j : Nat) : Prop :=
  Cell n i j ∧ i + 1 ≤ j + width ∧ n + i + 1 ≤ 2 * j + slope

instance (n width slope i j : Nat) : Decidable (Retained n width slope i j) := by
  unfold Retained Cell
  infer_instance

def Magog (n : Nat) (x : Grid) : Prop :=
  ∀ i j, Cell n i j →
    1 ≤ x i j ∧ x i j ≤ j ∧
      (i < n → x (i + 1) j ≤ x i j ∧ x i j ≤ x (i + 1) (j + 1))

def Local (n width slope : Nat) (x : Grid) : Prop :=
  (∀ i j, Retained n width slope i j → 1 ≤ x i j ∧ x i j ≤ j) ∧
  (∀ i j, Retained n width slope (i + 1) j → Retained n width slope i j →
    x (i + 1) j ≤ x i j) ∧
  (∀ i j, Retained n width slope i j → Retained n width slope (i + 1) (j + 1) →
    x i j ≤ x (i + 1) (j + 1))

def fill (n width slope : Nat) (x : Grid) : Grid :=
  fun i j => if Retained n width slope i j then x i j else 1

theorem retained_up {n width slope i j : Nat} (hcell : Cell n i j)
    (h : Retained n width slope (i + 1) j) : Retained n width slope i j := by
  obtain ⟨_, hw, hs⟩ := h
  exact ⟨hcell, by omega, by omega⟩

theorem retained_down_right {n width slope i j : Nat} (hi : i < n)
    (h : Retained n width slope i j) : Retained n width slope (i + 1) (j + 1) := by
  obtain ⟨⟨hj, hji, _⟩, hw, hd⟩ := h
  exact ⟨⟨by omega, by omega, by omega⟩, by omega, by omega⟩

theorem fill_magog {n width slope : Nat} {x : Grid} (h : Local n width slope x) :
    Magog n (fill n width slope x) := by
  have bounds : ∀ i j, Cell n i j →
      1 ≤ fill n width slope x i j ∧ fill n width slope x i j ≤ j := by
    intro i j hc
    by_cases hr : Retained n width slope i j
    · simpa [fill, hr] using h.1 i j hr
    · simpa [fill, hr] using hc.1
  intro i j hc
  refine ⟨(bounds i j hc).1, (bounds i j hc).2, ?_⟩
  intro hi
  constructor
  · by_cases hs : Retained n width slope (i + 1) j
    · have ht := retained_up hc hs
      simpa [fill, hs, ht] using h.2.1 i j hs ht
    · simpa only [fill, ite_eq_right hs] using (bounds i j hc).1
  · by_cases hs : Retained n width slope i j
    · have ht := retained_down_right hi hs
      simpa [fill, hs, ht] using h.2.2 i j hs ht
    · have hc' : Cell n (i + 1) (j + 1) :=
        ⟨by omega, Nat.succ_le_succ hc.2.1, by omega⟩
      simpa only [fill, ite_eq_right hs] using (bounds (i + 1) (j + 1) hc').1

theorem locally_iff_extends {n width slope : Nat} {x : Grid} :
    Local n width slope x ↔
      ∃ y : Grid, Magog n y ∧
        ∀ i j, Retained n width slope i j → y i j = x i j := by
  constructor
  · intro hx
    exact ⟨fill n width slope x, fill_magog hx, fun i j h => ite_eq_left h⟩
  · rintro ⟨y, hy, heq⟩
    refine ⟨?_, ?_, ?_⟩
    · intro i j h
      rw [← heq i j h]
      exact ⟨(hy i j h.1).1, (hy i j h.1).2.1⟩
    · intro i j hs ht
      rw [← heq _ _ hs, ← heq _ _ ht]
      exact ((hy i j ht.1).2.2 (by have := hs.1.2.2; omega)).1
    · intro i j hs ht
      rw [← heq _ _ hs, ← heq _ _ ht]
      exact ((hy i j hs.1).2.2 (by have := ht.1.2.2; omega)).2

abbrev BoundedGrid (n : Nat) := Fin (n + 1) → Fin (n + 1) → Fin (n + 1)

def entry {n : Nat} (array : BoundedGrid n) : Grid :=
  fun i j =>
    if hi : i < n + 1 then
      if hj : j < n + 1 then (array ⟨i, hi⟩ ⟨j, hj⟩).val else 0
    else 0

def asBounded {n : Nat} {x : Grid} (hx : Magog n x) : BoundedGrid n :=
  fun i j =>
    if hc : Cell n i.val j.val then
      ⟨x i.val j.val, by
        have hbound := (hx i.val j.val hc).2.1
        have ⟨_, hji, hin⟩ := hc
        omega⟩
    else 0

theorem entry_asBounded {n : Nat} {x : Grid} (hx : Magog n x)
    {i j : Nat} (hc : Cell n i j) : entry (asBounded hx) i j = x i j := by
  have hi : i < n + 1 := Nat.lt_succ_of_le hc.2.2
  have hj : j < n + 1 := by have ⟨_, hji, hin⟩ := hc; omega
  simp [entry, asBounded, hi, hj, hc]

theorem locally_iff_bounded_extension {n width slope : Nat} {x : Grid} :
    Local n width slope x ↔
      ∃ array : BoundedGrid n, Magog n (entry array) ∧
        ∀ i j, Retained n width slope i j → entry array i j = x i j := by
  constructor
  · intro h
    obtain ⟨y, hy, heq⟩ := locally_iff_extends.mp h
    refine ⟨asBounded hy, ?_, ?_⟩
    · intro i j hc
      rw [entry_asBounded hy hc]
      refine ⟨(hy i j hc).1, (hy i j hc).2.1, ?_⟩
      intro hi
      have hl : Cell n (i + 1) j := ⟨hc.1, Nat.le_trans hc.2.1 (Nat.le_succ i), by omega⟩
      have hr : Cell n (i + 1) (j + 1) := ⟨by omega, Nat.succ_le_succ hc.2.1, by omega⟩
      rw [entry_asBounded hy hl, entry_asBounded hy hr]
      exact (hy i j hc).2.2 hi
    · intro i j hr
      rw [entry_asBounded hy hr.1, heq i j hr]
  · rintro ⟨array, harray, heq⟩
    exact locally_iff_extends.mpr ⟨entry array, harray, heq⟩

#print axioms locally_iff_bounded_extension

end GanglMagogExtension
