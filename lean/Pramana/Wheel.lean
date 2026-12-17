/-!
# Dignāga's wheel of reasons (Hetucakra)

A thesis has the form "`paksha` has property `S`, because it has property `H`".
Similar cases (sapakṣa) are the other things that have `S`.
Dissimilar cases (vipakṣa) are the other things that lack `S`.
The subject itself is excluded from both.
-/
namespace Pramana

inductive Spread | all | none | some
  deriving DecidableEq, Repr

inductive Verdict | valid | contradictory | inconclusive
  deriving DecidableEq, Repr

/-- How far `H` extends over a list of cases.
An empty list counts as `none`, a modelling choice. -/
def spread {α : Type} (H : α → Bool) (cases : List α) : Spread :=
  if cases.any H then (if cases.all H then .all else .some) else .none

/-- The nine cells: (similar cases, dissimilar cases). -/
def verdict : Spread → Spread → Verdict
  | .all,  .none => .valid          -- cell 2
  | .some, .none => .valid          -- cell 8
  | .none, .all  => .contradictory  -- cell 4
  | .none, .some => .contradictory  -- cell 6
  | _,     _     => .inconclusive   -- cells 1, 3, 5, 7, 9

/-! ## The traditional nine examples, all about sound -/

inductive Thing | sound | space | atom | action | pot | lightning
  deriving DecidableEq, Repr
open Thing

def domain : List Thing := [sound, space, atom, action, pot, lightning]

def permanent   : Thing → Bool | space | atom => true | _ => false
def impermanent : Thing → Bool | action | pot | lightning => true | _ => false
def knowable    : Thing → Bool | _ => true
def produced    : Thing → Bool | action | pot | lightning => true | _ => false
def effortful   : Thing → Bool | action | pot => true | _ => false
def notEffortful : Thing → Bool | space | atom | lightning => true | _ => false
def audible     : Thing → Bool | sound => true | _ => false
def incorporeal : Thing → Bool | sound | space | action => true | _ => false

/-- `S` and `notS` are given separately because the status of the subject
is exactly what is in dispute. -/
def judge (S H : Thing → Bool) : Spread × Spread × Verdict :=
  let others := domain.filter (· != sound)
  let sa := spread H (others.filter S)
  let vi := spread H (others.filter (fun x => !S x))
  (sa, vi, verdict sa vi)

theorem cell1 : judge permanent knowable        = (.all,  .all,  .inconclusive)  := by decide
theorem cell2 : judge impermanent produced      = (.all,  .none, .valid)         := by decide
theorem cell3 : judge effortful impermanent     = (.all,  .some, .inconclusive)  := by decide
theorem cell4 : judge permanent produced        = (.none, .all,  .contradictory) := by decide
theorem cell5 : judge permanent audible         = (.none, .none, .inconclusive)  := by decide
theorem cell6 : judge permanent effortful       = (.none, .some, .contradictory) := by decide
theorem cell7 : judge notEffortful impermanent  = (.some, .all,  .inconclusive)  := by decide
theorem cell8 : judge impermanent effortful     = (.some, .none, .valid)         := by decide
theorem cell9 : judge permanent incorporeal     = (.some, .some, .inconclusive)  := by decide

/-! ## The three conditions (trairūpya), for any domain -/

def Trairupya {α : Type} (p : α) (H S : α → Prop) : Prop :=
  H p ∧ (∃ x, x ≠ p ∧ S x ∧ H x) ∧ (∀ x, x ≠ p → ¬ S x → ¬ H x)

/-- The wheel says "valid" exactly when the second and third conditions hold. -/
theorem valid_iff {α : Type} (H : α → Bool) (sa vi : List α) :
    verdict (spread H sa) (spread H vi) = .valid ↔
      (∃ x ∈ sa, H x = true) ∧ (∀ x ∈ vi, H x = false) := by
  have ha : sa.any H = true ↔ ∃ x ∈ sa, H x = true := List.any_eq_true
  have hv : (∀ x ∈ vi, H x = false) ↔ vi.any H = false := by
    simp [List.any_eq_false]
  rw [← ha, hv]
  unfold spread
  cases sa.any H <;> cases sa.all H <;> cases vi.any H <;> cases vi.all H <;>
    simp [verdict]

/-- A reason can meet all three conditions while the thesis is false.
The three conditions are not deductive validity, because the subject is
left out of the third one. -/
theorem trairupya_not_deductive :
    ∃ (p : Bool) (H S : Bool → Prop), Trairupya p H S ∧ ¬ S p := by
  refine ⟨true, fun _ => True, fun x => x = false, ⟨trivial, ?_, ?_⟩, by simp⟩
  · exact ⟨false, by simp, rfl, trivial⟩
  · intro x hx hs
    cases x <;> simp at hx hs

/-- A tempting mistake: require every similar case to have the reason.
That wrongly rejects cell 8. -/
theorem strict_reading_rejects_cell8 :
    ¬ (∀ x ∈ domain, x ≠ sound → impermanent x = true → effortful x = true) := by
  intro h
  have := h lightning (by decide) (by decide) rfl
  contradiction

end Pramana
