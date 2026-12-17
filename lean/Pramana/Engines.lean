import Pramana.Wheel
/-!
# Lean copies of the Dignaga and Dharmakirti engines in `pramana/engines.py`

`check_against_python.py` compares them with the Python on every input.
-/
namespace Pramana

inductive Presence | all | some | none | noInstances
  deriving DecidableEq, Repr

inductive Kind | svabhava | karya | anupalabdhi | other
  deriving DecidableEq, Repr

inductive Relation | tadatmya | tadutpatti | none
  deriving DecidableEq, Repr

structure Case where
  pakshadharmata : Bool
  established : Bool
  contradicted : Bool
  counterReason : Bool
  sapaksa : Presence
  vipaksa : Presence
  kind : Kind := .other
  relation : Relation := .none
  perceptible : Bool := false

def Presence.toSpread : Presence → Option Spread
  | .all => Option.some .all
  | .some => Option.some .some
  | .none => Option.some .none
  | .noInstances => Option.none

def basic (c : Case) : Bool :=
  c.established && c.pakshadharmata && !c.contradicted

/-- `Option.none` means the engine abstains. -/
def dignaga (c : Case) : Option Bool :=
  if !basic c then Option.some false else
  match c.sapaksa.toSpread, c.vipaksa.toSpread with
  | Option.some s, Option.some v =>
      Option.some (decide (verdict s v = .valid) && !c.counterReason)
  | _, _ => Option.none

def dharmakirti (c : Case) : Option Bool :=
  Option.some <|
    if !basic c || c.counterReason then false
    else if c.kind = .anupalabdhi then c.perceptible
    else if c.vipaksa = .all ∨ c.vipaksa = .some then false
    else (c.kind = .svabhava && c.relation = .tadatmya) ||
         (c.kind = .karya && c.relation = .tadutpatti)

theorem dignaga_valid_iff (c : Case) :
    dignaga c = Option.some true ↔
      basic c = true ∧ c.counterReason = false ∧
      (c.sapaksa = .all ∨ c.sapaksa = .some) ∧ c.vipaksa = .none := by
  obtain ⟨p, e, x, r, s, v, k, rel, per⟩ := c
  cases s <;> cases v <;> cases p <;> cases e <;> cases x <;> cases r <;>
    simp [dignaga, basic, Presence.toSpread, verdict]

/-- As the engines are written, Dharmakirti is not simply stricter than Dignaga:
an identity reason with no sapaksa instance passes one and fails the other. -/
theorem dharmakirti_not_within_dignaga :
    ∃ c : Case, c.kind ≠ .anupalabdhi ∧
      dharmakirti c = Option.some true ∧ dignaga c = Option.some false :=
  ⟨{ pakshadharmata := true, established := true, contradicted := false,
     counterReason := false, sapaksa := .none, vipaksa := .none,
     kind := .svabhava, relation := .tadatmya }, by decide, by decide, by decide⟩

end Pramana
