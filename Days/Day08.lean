import Aoc.Basic

namespace Aoc.Day08

def parse (input : String) : String × Nat × Nat :=
  let input_lines := lines input
  let seed := (input_lines[0]!.splitOn " ").getLast!
  let pstart := (input_lines[1]!.splitOn " ").getLast!.toNat!
  let plen := (input_lines[2]!.splitOn " ").getLast!.toNat!
  (seed, pstart, plen)

def substr (s : String) (start len : Nat) : String :=
    ((s.drop start).take len).copy


def solve1 (seed: String) (pstart plen: Nat) : String := Id.run do
  let mut ans := seed
  let mut N := 1
  while ans.length < pstart + plen do
    let cur := substr ans (N - 1) N
    ans := ans ++ (String.ofList cur.toList.reverse)
    N := N + 1
  substr ans (pstart - 1) plen

def part1 (data : String × Nat × Nat) : String :=
  let (seed, pstart, plen) := data
  solve1 seed pstart plen



def solve2rec (pos N curlen: Nat): Nat :=
  if pos < curlen then
    pos
  else
    let npos := solve2rec pos (N + 1) (curlen + N)
    if npos < curlen then
      npos
    else
      let off := curlen + N - npos - 1
      N - 1 + off
termination_by pos + 1 - curlen + (1 - N)

def solve2 (seed: String) (pstart plen: Nat) : String := Id.run do
  let mut ans := ""
  let seed := seed.toList
  for pos in [pstart-1:pstart+plen-1] do
    let res := solve2rec pos 1 seed.length
    ans := ans.push seed[res]!
  ans

def part2 (data : String × Nat × Nat) : String :=
  let (seed, pstart, plen) := data
  let offset := 10^14
  solve2 seed (pstart+offset) plen

def solution : Solution := .of parse part1 part2

#examples part1
  "day08" => "dceacbed"

#examples part2
  "day08" => "edebcaac"

end Aoc.Day08
