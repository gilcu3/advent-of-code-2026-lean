import Aoc.Basic

namespace Aoc.Day02

def parse (input : String) : String :=
  lines input |>.head!

def compute (a: Nat) (b: Nat) : Nat :=
  if a >= b then
    b + 6 - a
  else
    b - a

def solve1 (program: String) : Nat := Id.run do
  let ar := "roygbv"
  let mut ans := 0
  let mut cur := 0
  for c in program do
    let mut idx := 0
    for cc in ar do
      if c == cc then
        ans := ans + (compute cur idx)
        cur := idx
      idx := idx + 1
  return ans


def part1 (program : String) : Nat :=
  solve1 program


def solve2 (program: String) : Nat := Id.run do
  let ar := "oygbvr"
  let mut ans := 0
  let mut last := 0
  let mut idx := 0
  for cc in ar.revChars do
    let mut is_first := true
    for c in program do
        
        if c == cc then
          if is_first then
            ans := ans + 6 - (idx - last)
            is_first := false
            last := idx
          else
            ans := ans + 6
          
    idx := idx + 1
  return ans

  
def part2 (program : String) : Nat :=
  solve2 program

def solution : Solution := .of parse part1 part2

#examples part1
  "day02-1" => 16
  "day02-2" => 11
  "day02-3" => 30
  "day02-4" => 35

#examples part2
  "day02-5" => 32
  "day02-6" => 33
  "day02-7" => 55
  "day02-8" => 103

end Aoc.Day02
