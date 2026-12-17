/-!
# The catuṣkoṭi under three readings
-/
namespace Catuskoti

/-! ## Reading 1: the four corners as ordinary Lean propositions -/

/-- "Both" and "neither" are each contradictions, so they cannot be told apart. -/
theorem both_false (P : Prop) : ¬ (P ∧ ¬ P) := fun h => h.2 h.1
theorem neither_false (P : Prop) : ¬ (¬ P ∧ ¬ ¬ P) := fun h => h.2 h.1
theorem both_iff_neither (P : Prop) : (P ∧ ¬ P) ↔ (¬ P ∧ ¬ ¬ P) :=
  ⟨fun h => absurd h.1 h.2, fun h => absurd h.1 h.2⟩

/-! ## Reading 2: four truth values (Belnap-Dunn, FDE) -/

inductive V | t | f | b | n
  deriving DecidableEq, Repr

def neg : V → V | .t => .f | .f => .t | .b => .b | .n => .n

/-- Conjunction: the meet in the truth order. -/
def conj : V → V → V
  | .f, _ => .f | _, .f => .f
  | .t, y => y  | x, .t => x
  | .b, .b => .b | .n, .n => .n
  | _, _ => .f

/-- Even here, the formulas "P and not P" and "not P and not not P"
always take the same value. Four values alone do not separate
corners three and four if they are written as formulas. -/
theorem formulas_still_collapse (p : V) :
    conj p (neg p) = conj (neg p) (neg (neg p)) := by
  cases p <;> rfl

/-- Reading the corners as the values themselves does separate them,
but then they are exhaustive: they cannot all be rejected. -/
theorem cannot_reject_all_four (p : V) :
    ¬ (p ≠ .t ∧ p ≠ .f ∧ p ≠ .b ∧ p ≠ .n) := by
  cases p <;> simp

/-! ## Reading 3: add a fifth value (following Priest) -/

inductive V5 | t | f | b | n | e
  deriving DecidableEq, Repr

/-- Now all four corners can be rejected. -/
theorem can_reject_all_four :
    ∃ p : V5, p ≠ .t ∧ p ≠ .f ∧ p ≠ .b ∧ p ≠ .n :=
  ⟨.e, by decide, by decide, by decide, by decide⟩

end Catuskoti
