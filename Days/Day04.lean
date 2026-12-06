import Aoc.Basic

namespace Aoc.Day04

def parse (input : String) : List (List Char) :=
  lines input |>.map String.toList



def solve1 (bar: List Char) : Nat := Id.run do
  let n := bar.length
  for c in [1:n] do
    let mut possible := true
    for j in [0:c] do
      let mut k := j
      let mut cc := '?'
      while k < n do
        if cc == '?' && bar[k]! != '?' then
          cc := bar[k]!
        if bar[k]! != '?' && cc != bar[k]! then
          possible := false
          break
        k := k + c
      if !possible then
        break
    if possible then
      return c
  return n

  
def part1 (rows : List (List Char)) : Nat :=
  rows |>.map solve1 |>.sum

def part2 (rows : List (List Char)) : Nat :=
  rows |>.flatten |> solve1

def solution : Solution := .of parse part1 part2


#examples part1
  "day04-1" => 16

#examples part2
  "day04-2" => 16

end Aoc.Day04
