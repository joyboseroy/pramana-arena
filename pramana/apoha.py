"""A small model of apoha: a word picks things out by exclusion.

This is one computational reconstruction, not Dignaga's own formulation.
The only primitive is which particulars are told apart from which. No
universal ("cowness") appears anywhere.

    exclude(A)   = everything told apart from every member of A
    word(A)      = exclude(exclude(A))

The double exclusion is the same closure used in formal concept analysis and
in orthocomplemented lattices. It returns at least the examples in A and may
return more, which is how a word learnt from examples extends to new things.
If every two distinct things are told apart, it returns exactly A, and the
double negation does no work. So the content lies in the relation, which is
where the old charge of circularity applies.

Run:  python3 -m pramana.apoha
"""
from __future__ import annotations

from typing import Dict, FrozenSet, Iterable, Set, Tuple

Relation = Set[Tuple[str, str]]


def told_apart(pairs: Iterable[Tuple[str, str]]) -> Relation:
    """Symmetric closure. Nothing may be told apart from itself."""
    out: Relation = set()
    for a, b in pairs:
        if a == b:
            raise ValueError("a particular cannot be told apart from itself")
        out |= {(a, b), (b, a)}
    return out


def exclude(group: Iterable[str], domain: Iterable[str], apart: Relation) -> FrozenSet[str]:
    group = list(group)
    return frozenset(x for x in domain if all((x, a) in apart for a in group))


def word(examples: Iterable[str], domain: Iterable[str], apart: Relation) -> FrozenSet[str]:
    domain = list(domain)
    return exclude(exclude(examples, domain, apart), domain, apart)


DOMAIN = ("brown_cow", "white_cow", "black_cow", "horse", "pot")
# Cows are not told apart from one another; each is told apart from the rest.
APART = told_apart(
    [(c, x) for c in ("brown_cow", "white_cow", "black_cow") for x in ("horse", "pot")]
    + [("horse", "pot")]
)


if __name__ == "__main__":
    examples = {"brown_cow", "white_cow"}
    print("examples:", sorted(examples))
    print("excluded:", sorted(exclude(examples, DOMAIN, APART)))
    print("word    :", sorted(word(examples, DOMAIN, APART)))
