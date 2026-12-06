import Aoc.Basic
import Std.Data.HashMap.Basic

namespace Aoc.Day01

def parse (input : String) : List Nat :=
  lines input |>.map String.toNat!


def mostCommon (cmp : Nat → Nat → Bool) (xs : List Nat) : List Nat := Id.run do
  let mut counts : Std.HashMap Nat Nat := {}
  let mut best1 := 0
  let mut best2 := 0 
  let mut best3 := 0 
  let mut c1 := 0
  let mut c2 := 0
  let mut c3 := 0
  for x in xs do
    let c := counts.getD x 0 + 1
    counts := counts.insert x c
  for x in counts.toList do
    if cmp x.snd c1 || c1 == 0 then
      c3 := c2
      c2 := c1
      best3 := best2
      best2 := best1
      best1 := x.fst
      c1 := x.snd
    else if cmp x.snd c2 || c2 == 0 then
      c3 := c2
      best3 := best2
      c2 := x.snd
      best2 := x.fst
    else if cmp x.snd c3 || c3 == 0 then
      c3 := x.snd
      best3 := x.fst
  return [best1, best2, best3]

def part1 (rows : List Nat) : Nat :=
  let bests := mostCommon (· > ·) rows
  bests.prod

def part2 (rows : List Nat) : Nat :=
  let bests := mostCommon (· < ·) rows
  bests.prod

def solution : Solution := .of parse part1 part2

#examples part1
  "day01" => 186276

#examples part2
  "day01" => 193050

end Aoc.Day01
