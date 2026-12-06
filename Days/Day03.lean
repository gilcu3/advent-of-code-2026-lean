import Aoc.Basic

namespace Aoc.Day03



def parse (input : String) : List (List Char) :=
  lines input |>.map String.toList

def solve1 (mat: List (List Char)) : Nat := Id.run do
  let n := mat.length
  let m := mat[0]!.length
  let mut ans := 0
  for i in [0:n] do
    for j in [0:m] do
      if mat[i]![j]! == '#' then
        for k in [1:max n m] do
          let ik := i + k
          let jk := j + k
          if ik >= n || jk >= m then
            break
          if mat[i]![jk]! == '#' && mat[ik]![j]! == '#' && mat[ik]![jk]! == '#' then
            ans := ans + 1
  return ans

def part1 (mat : List (List Char)) : Nat :=
  solve1 mat

def rotate (x: Int32) (y: Int32) : Int32 × Int32 :=
  (y, -x)
  
def solve2 (mat: List (List Char)) : Nat := Id.run do
    let n := mat.length
    let m := mat[0]!.length
    let mut ans := 0
    for i1 in [0:n] do
      for j1 in [0:m] do
        if mat[i1]![j1]! == '#' then
          for i2 in [0:n] do
            if i1 + i2 >= n then
              break
            for j2 in [1:m] do
              if j1 + j2 >= m then
                break
              let mut cur := (i1.toInt32, j1.toInt32)
              let mut dir := (i2.toInt32, j2.toInt32)
              let mut good := true
              for _ in [0:3] do
                cur := (cur.fst + dir.fst, cur.snd + dir.snd)
                if !(cur.fst >= 0 && cur.fst < n.toInt32 && cur.snd >= 0 && cur.snd < m.toInt32 && mat[cur.fst.toNatClampNeg]![cur.snd.toNatClampNeg]! == '#') then
                  good := false
                  break
                dir := rotate dir.fst dir.snd
              if good then
                ans := ans + 1
    return ans

  
def part2 (mat : List (List Char)) : Nat :=
  solve2 mat

def solution : Solution := .of parse part1 part2

#examples part1
  "day03-1" => 1
  "day03-2" => 5
  "day03-3" => 30

#examples part2
  "day03-4" => 6
  "day03-5" => 5
  "day03-6" => 196

end Aoc.Day03
