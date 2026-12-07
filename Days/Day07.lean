import Aoc.Basic
import Std.Data.HashMap.Basic
import Std.Data.HashSet.Basic

namespace Aoc.Day07


structure Point where
  x: Int32
  y: Int32
deriving Repr, DecidableEq, Inhabited

structure Equation where
  target: Point
  vars: List (Int32 × String)
deriving Repr, DecidableEq, Inhabited

instance : Add Point where
  add a b := ⟨a.x + b.x, a.y + b.y⟩

instance : Neg Point where
  neg a := ⟨-a.x, -a.y⟩

instance : Sub Point where
  sub a b := ⟨a.x - b.x, a.y - b.y⟩

instance : HDiv Point Int32 Point where
  hDiv a b := ⟨a.x / b, a.y / b⟩

instance : HMul Point Int32 Point where
  hMul a b := ⟨a.x * b, a.y * b⟩
  
instance : OfNat Point 0 where
  ofNat := ⟨0, 0⟩

inductive RelPos where
  | pos (p: Point)
  | from (distance: Point) (other: String)
  | between (p1: String) (p2: String)
deriving Repr, DecidableEq, Inhabited


def contains (eq: Equation) (pivot: String) : Bool := Id.run do
  for (_, v) in eq.vars do
    if v == pivot then
      return true
  return false

def get (eq: Equation) (pivot: String) : Int32 := Id.run do
    for (w, v) in eq.vars do
      if v == pivot then
        return w
    return 0


def gcd32 (a b : Int32) : Int32 := (Int.gcd a.toInt b.toInt).toInt32


def simplify (eq1: Equation) (eq2: Equation) (pivot: String): Equation := Id.run do
  let mut vars := []
  let eq2p := get eq2 pivot
  let eq1p := get eq1 pivot
  let g := gcd32 eq2p eq1p
  let m2 := eq2p / g
  let m1 := eq1p / g
  for (w, v) in eq2.vars do
    let nw := (get eq1 v) * m2 - w * m1
    if nw != 0 then
      vars := vars ++ [(nw, v)]
  for (w, v) in eq1.vars do
    if !(contains eq2 v) && w != 0 then
      vars := vars ++ [(w * m2, v)]
  {target := eq1.target * m2 - eq2.target * m1, vars := vars}



def parseInt32 (s : String) : Int32 :=
    (s.dropPrefix "+").toString.toInt!.toInt32

def parsePoint (s : String) : Point :=
    match s.splitOn "," with
    | [x, y] => ⟨parseInt32 x, parseInt32 y⟩
    | _      => unreachable!

def parseLine (line : String) : String × RelPos :=
  match line.splitOn " " with
    | [name, "is", "at", p]                => (name, RelPos.pos (parsePoint p))
    | [name, "is", d, "from", other]       => (name, RelPos.from (parsePoint d) other)
    | [name, "is", "between", a, "and", b] => (name, RelPos.between a b)
    | _ => unreachable!

def parse (input : String) : List (String × RelPos) :=
  lines input |>.map parseLine

def dfs (max_depth: Nat) (graph: Std.HashMap String (List RelPos)) (target: String) (seen: Std.HashSet String) (values: Std.HashMap String Point ) :  Std.HashMap String Point := Id.run do
  if max_depth <= 0 then
    return values
  else if values.contains target || seen.contains target then
    return values
  else
    let nseen := seen.insert target
    for edge in graph.get! target do
      match edge with
        | RelPos.pos p =>
          let values := values.insert target p
          return values
        | RelPos.from distance other => 
            let mut values := dfs (max_depth - 1) graph other nseen values
            if values.contains other then
              let pother := values.get! other
              values := values.insert target (pother + distance)
              return values
        | RelPos.between p1 p2 => 
            let values := dfs (max_depth - 1) graph p1 nseen values
            if values.contains p1 then
              let mut values := dfs (max_depth - 1) graph p2 nseen values
              if values.contains p2 then
                values := values.insert target (((values.get! p1) + (values.get! p2)) / (2: Int32))
                return values
    return values


def solve1 (rels : List (String × RelPos)) (target: String) : Point := Id.run do
  let mut graph : Std.HashMap String (List RelPos) := {}
  for (pname, ppos) in rels do
    graph := graph.insert pname ((graph.getD pname []) ++ [ppos])
  let mut values := dfs 100000 graph target {} {}
  values.get! target

def solve2 (rels : List (String × RelPos)) (target: String) : Point := Id.run do
  let mut eqs: List Equation := []
  for (v, rel) in rels do
    match rel with
      | RelPos.pos p =>
        eqs := eqs ++ [{target := p, vars := [(1, v)]}]
      | RelPos.from d p =>
        eqs := eqs ++ [{target := d, vars := [(1, v), (-1, p)]}]
      | RelPos.between p1 p2 =>
        eqs := eqs ++ [{target := 0, vars := [(2, v), (-1, p1), (-1, p2)]}]

  let mut idx := 0
  for i in [0:eqs.length] do
    if contains eqs[i]! target then
      let tmp := eqs[idx]!
      eqs := eqs.set idx eqs[i]!
      eqs := eqs.set i tmp
      idx := idx + 1
  -- assumption
  if get eqs[0]! target != 1 || idx != 1 then
    panic! "this should be true"
  -- This is a typical non-general hacky gaussian elimination implementation
  let mut pivoted := []
  let mut cure := 0
  
  while eqs[0]!.vars.length > 1 && cure < eqs.length do
    let mut pivot := none
    if !(pivoted.contains target) then
      pivot := some target
    else
      for (_, v) in eqs[0]!.vars do
        if !(pivoted.contains v) then
          pivot := some v
          break
    if pivot.isNone then
      panic! "found no pivot"
    let rpivot := pivot.get!
    pivoted := pivoted ++ [rpivot]
    for i in [cure:eqs.length] do
      let w := get eqs[i]! rpivot
      if w != 0 then
        let tmp := eqs[cure]!
        eqs := eqs.set cure eqs[i]!
        eqs := eqs.set i tmp
        break
    if get eqs[cure]! rpivot == 0 then
      panic! "no good equation for pivot"

    for i in [0:eqs.length] do
      if i != cure && (get eqs[i]! rpivot) != 0 then
        eqs := eqs.set i (simplify eqs[i]! eqs[cure]! rpivot)
    cure := cure + 1

  eqs[0]!.target / eqs[0]!.vars[0]!.fst
  
def part1 (rows : List (String × RelPos)) : String :=
  let res := solve1 rows "SHOVEL"
  s!"{res.x},{res.y}"

def part2 (rows : List (String × RelPos)) : String :=
  let res := 
    if rows.length <= 10 then
      solve2 rows "SHOVEL"
    else
      solve2 rows "X"
  s!"{res.x},{res.y}"

def solution : Solution := .of parse part1 part2

#examples part1
  "day07" => "10185,13797"

#examples part2
  "day07" => "10185,13797"

end Aoc.Day07
