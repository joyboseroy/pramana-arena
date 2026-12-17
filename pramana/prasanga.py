"""Prasanga: refute a thesis using only what its holder accepts.

The checker asserts nothing of its own. Given an opponent's thesis and
commitments it asks whether they can all be true together, and if not, which
commitments are needed to show it. A refuted thesis does not establish its
opposite.

The premises follow the discussion of MMK 1.1 in Candrakirti's Prasannapada,
chapter 1, in Anne MacDonald's translation (In Clear Words, Vol. II, Vienna
2015). Section numbers below are hers. Buddhapalita was read only as quoted
there. The S6/S7 route and a check on the others come from Siderits and
Katsura, Nagarjuna's Middle Way (2013), on verses 1.1 and 1.2. Splitting the arguments into rules is our reconstruction, and the
opponent profiles are illustrations, not reports of any school's texts.

Python 3.9+, no dependencies. Run:  python3 -m pramana.prasanga
"""
from __future__ import annotations

from itertools import combinations
from typing import Dict, FrozenSet, List, NamedTuple, Sequence, Tuple


class Rule(NamedTuple):
    """If every literal in `body` holds then `head` holds. "~x" means not x."""
    key: str
    body: Tuple[str, ...]
    head: str
    text: str


RULES: Dict[str, Rule] = {r.key: r for r in [
    # from itself: Buddhapalita's two reasons (s. 22), expanded in s. 24
    Rule("S1", ("self",), "exists_already",
         "If a thing arises from itself, it exists before it arises."),
    Rule("S2", ("exists_already",), "~purpose",
         "Arising again has no point for what already exists."),
    Rule("S3", ("arises",), "purpose", "Arising has a point."),
    Rule("S4", ("exists_already", "arises"), "never_stops",
         "If what exists arises again, nothing stops it arising forever."),
    Rule("S5", (), "~never_stops", "Arising does not go on forever."),
    # MMK 1.2ab as the Akutobhaya reads it (Siderits and Katsura)
    Rule("S6", ("self",), "nature_in_cause",
         "If a thing arises from itself, its own nature is already in what it arises from."),
    Rule("S7", (), "~nature_in_cause",
         "It is not found there: unlit fuel is not hot."),
    # from another: Buddhapalita's consequence (s. 62), with s. 61
    Rule("O1", ("other",), "otherness_suffices",
         "If a thing arises from another, being other is what makes something its cause."),
    Rule("O2", ("otherness_suffices",), "anything_from_anything",
         "If being other is enough, anything can arise from any other thing."),
    Rule("O3", (), "~anything_from_anything",
         "Not everything arises from every other thing."),
    Rule("O4", ("other",), "other_already_there",
         "Arising from another needs an other with its own being in the conditions."),
    Rule("O5", (), "~other_already_there",
         "No own being is found in the conditions (Nagarjuna's claim; MMK 1.3, or 1.2 in Siderits and Katsura)."),
    # from both (s. 64)
    Rule("B1", ("both",), "self", "Arising from both includes arising from itself."),
    Rule("B2", ("both",), "other", "Arising from both includes arising from another."),
    Rule("B3", ("both",), "each_can_produce",
         "Two can produce together only if each has some capacity alone."),
    Rule("B4", (), "~each_can_produce", "Neither has that capacity alone."),
    # without a cause (s. 65, 66)
    Rule("N1", ("causeless",), "unrestricted",
         "If a thing arises without a cause, nothing restricts where or when."),
    Rule("N2", ("unrestricted",), "anything_from_anything",
         "Without restriction, everything arises from everything, all the time."),
    Rule("N3", ("causeless",), "nothing_perceived",
         "A world without causes would not be perceived, like a lotus in the sky."),
    Rule("N4", (), "~nothing_perceived", "The world is perceived."),
]}

THESES = ("self", "other", "both", "causeless")


def consistent(facts: Sequence[str], rules: Sequence[Rule]) -> bool:
    """Forward chaining. "~x" means not x; rule bodies are positive atoms.

    For rules of this shape (Horn clauses) this is complete for classical logic.
    """
    known = set(facts)
    changed = True
    while changed:
        changed = False
        for r in rules:
            if r.head not in known and all(b in known for b in r.body):
                known.add(r.head)
                changed = True
    return not any(x.startswith("~") and x[1:] in known for x in known)


def refutations(thesis: str, accepted: Sequence[str]) -> List[FrozenSet[str]]:
    """Every minimal set of accepted rules that rules out `thesis`.

    The opponent holds that the thing does arise, by way of `thesis`.
    An empty list means the reductio does not go through.
    """
    facts = ("arises", thesis)
    found: List[FrozenSet[str]] = []
    for size in range(len(accepted) + 1):
        for keys in combinations(sorted(accepted), size):
            if any(prior <= set(keys) for prior in found):
                continue
            if not consistent(facts, [RULES[k] for k in keys]):
                found.append(frozenset(keys))
    return found


ALL = tuple(RULES)

PROFILES: Dict[str, Tuple[str, str, Tuple[str, ...]]] = {
    # name: (thesis, description, accepted rules)
    "grants-all-self": ("self", "grants every premise", ALL),
    "grants-all-other": ("other", "grants every premise", ALL),
    "grants-all-both": ("both", "grants every premise", ALL),
    "grants-all-causeless": ("causeless", "grants every premise", ALL),
    "manifestation": ("self", "holds that arising is the manifesting of what already exists (denies S2, S4, S7; "
                      "Candrakirti argues in s. 33 that the refutation still applies)",
                      tuple(k for k in ALL if k not in ("S2", "S4", "S7"))),
    "causal-capacity": ("other", "holds that only things with the right capacity produce (denies O1, O5)",
                        tuple(k for k in ALL if k not in ("O1", "O5"))),
}


def report() -> str:
    lines = []
    for name, (thesis, description, accepted) in PROFILES.items():
        accepted = tuple(dict.fromkeys(accepted))
        found = refutations(thesis, accepted)
        lines.append(f"{name}: arises from '{thesis}', {description}")
        if not found:
            lines.append("  not refuted from these commitments")
        for keys in found:
            lines.append("  refuted using " + ", ".join(sorted(keys)))
    return "\n".join(lines)


if __name__ == "__main__":
    print(report())
