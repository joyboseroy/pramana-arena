import Pramana.Engines
open Pramana

def bools := [false, true]
def presences : List (String × Presence) :=
  [("all", .all), ("some", .some), ("none", .none), ("no_instances", .noInstances)]
def kinds : List (String × Kind) :=
  [("svabhava", .svabhava), ("karya", .karya), ("anupalabdhi", .anupalabdhi), ("other", .other)]
def relations : List (String × Relation) :=
  [("tadatmya", .tadatmya), ("tadutpatti", .tadutpatti), ("none", .none)]

def show' : Option Bool → String
  | some true => "valid" | some false => "invalid" | none => "abstain"

def main : IO Unit := do
  for p in bools do
  for e in bools do
  for x in bools do
  for r in bools do
  for s in presences do
  for v in presences do
  for k in kinds do
  for rel in relations do
  for per in bools do
    let c : Case := ⟨p, e, x, r, s.2, v.2, k.2, rel.2, per⟩
    IO.println s!"{p} {e} {x} {r} {s.1} {v.1} {k.1} {rel.1} {per} {show' (dignaga c)} {show' (dharmakirti c)}"
