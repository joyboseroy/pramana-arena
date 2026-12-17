/-!
# The four alternatives of MMK 1.1 as conditional refutations

Every premise is an explicit hypothesis. Lean shows what follows if the
opponent grants them, and nothing about whether the opponent should.
Premises follow Candrakirti, Prasannapada ch. 1, in A. MacDonald's translation
(2015), split into rules by us. Companion to `pramana/prasanga.py`.
-/
namespace Pramana.Prasanga

variable {arises self other both causeless existsAlready purpose neverStops
  othernessSuffices otherThere eachCan anything unrestricted nothingPerceived : Prop}

/-- Buddhapalita's first reason: the arising would be pointless. -/
theorem not_from_self (S1 : self → existsAlready) (S2 : existsAlready → ¬ purpose)
    (S3 : arises → purpose) : arises → ¬ self :=
  fun a s => S2 (S1 s) (S3 a)

/-- His second: it would never stop arising. -/
theorem not_from_self_regress (S1 : self → existsAlready)
    (S4 : existsAlready → arises → neverStops) (S5 : ¬ neverStops) :
    arises → ¬ self :=
  fun a s => S5 (S4 (S1 s) a)

theorem not_from_other (O1 : other → othernessSuffices)
    (O2 : othernessSuffices → anything) (O3 : ¬ anything) : ¬ other :=
  fun o => O3 (O2 (O1 o))

theorem not_from_both (B1 : both → self) (a : arises) (h : arises → ¬ self) : ¬ both :=
  fun b => h a (B1 b)

theorem not_causeless (N1 : causeless → unrestricted)
    (N2 : unrestricted → anything) (O3 : ¬ anything) : ¬ causeless :=
  fun c => O3 (N2 (N1 c))

/-- The Akutobhaya reading of verse 1.2ab: the nature is not in the cause. -/
theorem not_from_self_no_nature {natureInCause : Prop}
    (S6 : self → natureInCause) (S7 : ¬ natureInCause) : ¬ self :=
  fun s => S7 (S6 s)

theorem not_from_other_no_other (O4 : other → otherThere) (O5 : ¬ otherThere) :
    ¬ other :=
  fun o => O5 (O4 o)

theorem not_from_both_capacity (B3 : both → eachCan) (B4 : ¬ eachCan) : ¬ both :=
  fun b => B4 (B3 b)

theorem not_causeless_unperceived (N3 : causeless → nothingPerceived)
    (N4 : ¬ nothingPerceived) : ¬ causeless :=
  fun c => N4 (N3 c)

/-- "It does not arise" needs one further premise: that these exhaust the ways
of arising. (Section 69 argues that a creator god and the like fall under
self, other or both.) -/
theorem no_arising (four : arises → self ∨ other ∨ both ∨ causeless)
    (h1 : arises → ¬ self) (h2 : ¬ other) (h3 : ¬ both) (h4 : ¬ causeless) :
    ¬ arises := by
  intro a
  rcases four a with s | o | b | c
  · exact h1 a s
  · exact h2 o
  · exact h3 b
  · exact h4 c

/-- Bhaviveka's objection (s. 63): reversing a consequence commits its author to
another alternative. That follows if arising and the four alternatives are
both granted ... -/
theorem reversal_if_arising_granted (four : arises → self ∨ other ∨ both ∨ causeless)
    (a : arises) (h : ¬ other) : self ∨ both ∨ causeless := by
  rcases four a with s | o | b | c
  · exact Or.inl s
  · exact absurd o h
  · exact Or.inr (Or.inl b)
  · exact Or.inr (Or.inr c)

/-- ... but the denial alone asserts none of them, which is how a non-implicative
negation (s. 21) is meant. -/
theorem denial_alone_asserts_nothing :
    ∃ self other both causeless : Prop,
      ¬ other ∧ ¬ (self ∨ both ∨ causeless) :=
  ⟨False, False, False, False, not_false, fun h => h.elim id (fun h => h.elim id id)⟩

/-- Without S2 and S4 the other premises on self leave it standing. -/
theorem self_survives_without_S2_S4 :
    ∃ arises self existsAlready purpose neverStops : Prop,
      (self → existsAlready) ∧ (arises → purpose) ∧ ¬ neverStops ∧ arises ∧ self :=
  ⟨True, True, True, True, False, id, id, not_false, trivial, trivial⟩

/-- Without O1 and O5 arising from another stands. -/
theorem other_survives_without_O1_O5 :
    ∃ other othernessSuffices anything otherThere : Prop,
      (othernessSuffices → anything) ∧ ¬ anything ∧ (other → otherThere) ∧ other :=
  ⟨True, False, False, True, id, not_false, id, trivial⟩

end Pramana.Prasanga
