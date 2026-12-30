import Std

namespace GanglFiniteReplay

abbrev Cell := Nat × Nat
abbrev Grid := Array Nat

def cells (n : Nat) : List Cell :=
  (List.range' 1 n).flatMap fun i => (List.range' 1 i).map fun j => (i, j)

def inMagog (n k d : Nat) (i j : Nat) : Bool :=
  decide (i + 1 ≤ j + k ∧ n + i + 1 ≤ 2 * j + d)

def inGogam (n k l : Nat) (i j : Nat) : Bool :=
  decide (j ≤ k ∧ i + l + 1 < n + j)

theorem magogPaperCoordinates {n s j k d : Nat} (hs : 1 ≤ s) (hj : 1 ≤ j) :
    inMagog n k d (s + j - 1) j = true ↔ s ≤ k ∧ n + s ≤ j + d := by
  simp only [inMagog, decide_eq_true_eq]
  omega

theorem gogamPaperCoordinates {n i j k l : Nat} (hji : j ≤ i) :
    inGogam n k l i j = true ↔ j ≤ k ∧ i < j + (n - l - 1) := by
  by_cases h : l + 1 ≤ n
  · simp only [inGogam, decide_eq_true_eq]
    omega
  · simp only [inGogam, decide_eq_true_eq]
    omega

def figure5 : Array (Array Nat) :=
  #[#[], #[1], #[1,2], #[1,2,2], #[1,2,2,4], #[1,1,2,4,5],
    #[1,1,2,4,5,6], #[1,1,1,2,4,5,7], #[1,1,1,1,2,4,5,7],
    #[1,1,1,1,1,2,4,5,8], #[1,1,1,1,1,1,3,5,7,9]]

def figure5Cut (n k d : Nat) : List (List Nat) :=
  (List.range' 1 k).map fun s =>
    (List.range' 1 (n + 1 - s)).filterMap fun j =>
      let i := s + j - 1
      if inMagog n k d i j then some figure5[i]![j - 1]! else none

theorem figure5_matches_printed_example :
    figure5Cut 10 4 11 =
      [[1,2,2,4,5,6,7,7,8,9], [1,2,2,4,5,5,5,5,7], [2,2,4,4,4,4,5], [2,2,2,2,3]] := by
  decide +kernel

def entryAt (n : Nat) (grid : Grid) (i j : Nat) : Nat :=
  grid[i * (n + 1) + j]!

def put (n : Nat) (grid : Grid) (i j value : Nat) : Grid :=
  grid.set! (i * (n + 1) + j) value

def triangles (n : Nat) : List Grid :=
  let rec next (grid : Grid) (remaining : List Cell) : List Grid :=
    match remaining with
    | [] => [grid]
    | (i,j) :: rest =>
      let lo := if j = 1 then 1 else entryAt n grid (i - 1) (j - 1)
      let hi := if j = i then j else min j (entryAt n grid (i - 1) j)
      (List.range' lo (hi + 1 - lo)).flatMap fun value =>
        next (put n grid i j value) rest
  next (Array.replicate ((n + 1) * (n + 1)) 0) (cells n)

def reflect (n s : Nat) (grid : Grid) : Grid :=
  (List.range' 1 s).foldl (fun next j =>
    let a := entryAt n grid (s + 1) j
    let b := entryAt n grid (s + 1) (j + 1)
    let lo := if 1 < j then max a (entryAt n grid (s - 1) (j - 1)) else a
    let hi := if j < s then min b (entryAt n grid (s - 1) j) else b
    put n next s j (lo + hi - entryAt n grid s j)) grid

def evacuate (n : Nat) (grid : Grid) : Grid :=
  (List.range' 1 (n - 1)).reverse.foldl
    (fun state t => (List.range' 1 t).foldl (fun next s => reflect n s next) state) grid

def key (n : Nat) (mask : List Cell) (grid : Grid) : Nat :=
  mask.foldl (fun code (i,j) => code * (n + 1) + entryAt n grid i j) 0

def distinct (codes : List Nat) : Nat :=
  (codes.foldl (fun seen code => if seen.contains code then seen else code :: seen)
    []).length

def replay (n l r : Nat) : Nat × Nat × Nat :=
  let k := r + 2 - n
  let full := triangles n
  let left := (cells n).filter (fun (i,j) => inMagog n k (r - l) i j)
  let right := (cells n).filter (fun (i,j) => inGogam n k l i j)
  (full.length, distinct (full.map (key n left)),
    distinct (full.map (fun grid => key n right (evacuate n grid))))

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem first_width_two : replay 4 1 4 = (42, 28, 28) := by
  decide +kernel

#print axioms figure5_matches_printed_example
#print axioms first_width_two
#eval replay 5 1 6

end GanglFiniteReplay
