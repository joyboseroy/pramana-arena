/-!
# Emptiness of emptiness

A deliberately thin model: a thing is empty if it depends on something else.
The point is to show where the philosophical weight sits.
-/
namespace Emptiness

def Empty {α : Type} (dep : α → α → Prop) (x : α) : Prop :=
  ∃ y, y ≠ x ∧ dep x y

/-- If everything is empty, and emptiness is one of the things, then emptiness
is empty. The proof is one line: all the work is done by the premises. -/
theorem emptiness_is_empty {α : Type} (dep : α → α → Prop) (emptiness : α)
    (all_empty : ∀ x, Empty dep x) : Empty dep emptiness :=
  all_empty emptiness

inductive Item | pot | emptinessOfPot
  deriving DecidableEq

/-- Universal emptiness needs no independent foundation: two things that
depend on each other are enough for a model. -/
theorem mutual_dependence :
    ∀ x : Item, Empty (fun a b : Item => a ≠ b) x := by
  intro x
  cases x
  · exact ⟨.emptinessOfPot, by decide, by decide⟩
  · exact ⟨.pot, by decide, by decide⟩

/-- Drop the premise and the conclusion no longer follows: here the pot
depends on emptiness, but emptiness depends on nothing. Lean accepts this
model as readily as the other. -/
theorem reified_emptiness :
    let dep : Item → Item → Prop := fun a b => a = .pot ∧ b = .emptinessOfPot
    Empty dep .pot ∧ ¬ Empty dep .emptinessOfPot := by
  refine ⟨⟨.emptinessOfPot, by decide, rfl, rfl⟩, ?_⟩
  rintro ⟨_, _, h, _⟩
  exact Item.noConfusion h

end Emptiness
