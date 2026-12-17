/-!
# Exclusion twice over

For any symmetric "told apart from" relation. Companion to `pramana/apoha.py`.
-/
namespace Pramana.Apoha

variable {α : Type} (apart : α → α → Prop)

def exclude (A : α → Prop) : α → Prop := fun x => ∀ a, A a → apart x a

def word (A : α → Prop) : α → Prop := exclude apart (exclude apart A)

/-- The examples always fall under the word. -/
theorem examples_included (symm : ∀ x y, apart x y → apart y x)
    (A : α → Prop) (x : α) (h : A x) : word apart A x :=
  fun _ hy => symm _ _ (hy x h)

theorem exclude_antitone (A B : α → Prop) (h : ∀ x, A x → B x) (x : α)
    (hx : exclude apart B x) : exclude apart A x :=
  fun a ha => hx a (h a ha)

/-- Excluding three times is the same as excluding once. -/
theorem exclude_three (symm : ∀ x y, apart x y → apart y x)
    (A : α → Prop) (x : α) :
    exclude apart (word apart A) x ↔ exclude apart A x :=
  ⟨exclude_antitone apart _ _ (examples_included apart symm A) x,
   fun h => examples_included apart symm (exclude apart A) x h⟩

/-- Nothing falls both under a word and under what it excludes. -/
theorem no_overlap (irrefl : ∀ x, ¬ apart x x) (A : α → Prop) (x : α)
    (h : word apart A x) : ¬ exclude apart A x :=
  fun he => irrefl x (h x he)

/-- If all distinct things are told apart, nothing beyond the examples is
picked out. (Classical: it uses excluded middle.) -/
theorem collapses_to_examples (A : α → Prop) (x : α)
    (h : word (fun a b : α => a ≠ b) A x) : A x :=
  Classical.byContradiction fun nx =>
    h x (fun _ ha e => nx (e ▸ ha)) rfl

end Pramana.Apoha
