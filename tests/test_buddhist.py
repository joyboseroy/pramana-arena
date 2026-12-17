import itertools
import json
import os
import unittest

from pramana import apoha
from pramana.engines import WHEEL, dignaga
from pramana.model import Case
from pramana.prasanga import ALL, PROFILES, RULES, THESES, consistent, refutations

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def spread(reason, cases):
    hits = len(set(reason) & set(cases))
    if hits == 0:
        return "none"
    return "all" if hits == len(cases) else "some"


class TestNineExamples(unittest.TestCase):
    def test_each_example_lands_in_its_cell(self):
        with open(os.path.join(HERE, "data", "hetucakra_examples.json"), encoding="utf-8") as fh:
            data = json.load(fh)
        props = data["properties"]
        for ex in data["examples"]:
            similar = props[ex["thesis"]]
            dissimilar = [x for x in data["others"] if x not in similar]
            sap = spread(props[ex["reason"]], similar)
            vip = spread(props[ex["reason"]], dissimilar)
            self.assertEqual(WHEEL[(sap, vip)][0], ex["cell"], ex)
            case = Case(id=str(ex["cell"]), title="", thesis="", reason="",
                        pakshadharmata=True, hetu_established=True, sapaksa=sap, vipaksa=vip)
            self.assertEqual(dignaga(case).valid, ex["cell"] in (2, 8), ex)


class TestPrasanga(unittest.TestCase):
    def test_all_four_refuted_when_premises_granted(self):
        for thesis in THESES:
            self.assertTrue(refutations(thesis, ALL), thesis)

    def test_nothing_refuted_without_premises(self):
        for thesis in THESES:
            self.assertEqual(refutations(thesis, ()), [], thesis)

    def test_minimal_sets(self):
        def sets(*groups):
            return {frozenset(g.split()) for g in groups}

        self.assertEqual(set(refutations("self", ALL)), sets("S1 S2 S3", "S1 S4 S5", "S6 S7"))
        self.assertEqual(set(refutations("other", ALL)), sets("O1 O2 O3", "O4 O5"))
        self.assertEqual(set(refutations("causeless", ALL)), sets("N1 N2 O3", "N3 N4"))
        self.assertEqual(set(refutations("both", ALL)),
                         sets("B1 S1 S2 S3", "B1 S1 S4 S5", "B1 S6 S7", "B2 O1 O2 O3", "B2 O4 O5", "B3 B4"))

    def test_refuting_one_alternative_asserts_no_other(self):
        rules = [RULES[k] for k in ALL]
        self.assertTrue(consistent(("~self", "~other", "~both", "~causeless"), rules))

    def test_denying_one_premise_blocks_the_reductio(self):
        for name in ("manifestation", "causal-capacity"):
            thesis, _, accepted = PROFILES[name]
            self.assertEqual(refutations(thesis, accepted), [], name)


class TestApoha(unittest.TestCase):
    def test_word_extends_beyond_examples(self):
        got = apoha.word({"brown_cow", "white_cow"}, apoha.DOMAIN, apoha.APART)
        self.assertEqual(got, {"brown_cow", "white_cow", "black_cow"})

    def test_closure_properties_on_all_groups(self):
        d, r = apoha.DOMAIN, apoha.APART
        for n in range(len(d) + 1):
            for g in itertools.combinations(d, n):
                w = apoha.word(g, d, r)
                self.assertTrue(set(g) <= w)
                self.assertEqual(apoha.word(w, d, r), w)
                self.assertFalse(w & apoha.exclude(g, d, r))

    def test_collapses_when_everything_is_told_apart(self):
        d = apoha.DOMAIN
        r = apoha.told_apart(itertools.combinations(d, 2))
        for n in range(len(d) + 1):
            for g in itertools.combinations(d, n):
                self.assertEqual(apoha.word(g, d, r), set(g))


if __name__ == "__main__":
    unittest.main()
