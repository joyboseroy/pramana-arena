# Lean checks

Lean 4 (version in `lean-toolchain`), no Mathlib.

    cd lean && lake build              # checks the proofs
    cd .. && python3 lean/check_against_python.py

| File | Contents |
|---|---|
| `Pramana/Wheel.lean` | The nine cells with the traditional examples about sound; the three conditions are not deductive validity |
| `Pramana/Engines.lean` | Lean copies of the Dignaga and Dharmakirti engines, with two theorems about them |
| `Pramana/Prasanga.lean` | Each of the four refutations as an explicit conditional; concluding "no arising" needs the further premise that the four are exhaustive |
| `Pramana/Apoha.lean` | Properties of double exclusion for any symmetric relation |
| `Pramana/Catuskoti.lean` | The four corners in ordinary, four-valued and five-valued settings |
| `Pramana/Emptiness.lean` | "Emptiness is empty" depends entirely on the premises |

`check_against_python.py` runs both engines, in both languages, on all 6144 combinations of the fields they read. Agreement shows that the two encodings match each other, not that either matches the texts.

The five-valued theorem only says that a fifth value exists outside the four. It defines no consequence relation, so it is not a logic of the catuskoti.

## A point to check against the texts

The Dharmakirti engine accepts an identity reason even when `sapaksa` is `none`, which the Dignaga engine rejects. This may be intended (the connection does the work) or a gap in the rule.

## Related work

- [buddhist-comparative-logic](https://github.com/takuya50/buddhist-comparative-logic): Lean 4 and Isabelle/HOL
- D. A. Friedman, [Lean Scripture](https://doi.org/10.5281/zenodo.25168405) (2026), which includes Dignaga's wheel and a four-valued treatment of emptiness
- C. Chapman, [The Modal Catuskoti](https://philarchive.org/rec/CHATMC-9)
