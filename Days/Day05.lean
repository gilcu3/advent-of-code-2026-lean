import Aoc.Basic

namespace Aoc.Day05





inductive Op where
  | app (n : Nat)
  | mul (n : Nat)
  | div (n : Nat)
  | replace (a b : Char)
  | oct
  | bksp
  deriving Repr, DecidableEq, Inhabited

def digitsToNat! (ds : List Char) : Nat :=
    (ds.foldl (fun n c => n * 10 + (c.toNat - '0'.toNat)) 0)

def parseBody : List Char → Op
  | ['o', 'c', 't']      => Op.oct
  | ['b', 'k', 's', 'p'] => Op.bksp
  | '*' :: ds            => Op.mul (digitsToNat! ds)
  | '/' :: ds            => Op.div (digitsToNat! ds)
  | ds =>
    match ds.span Char.isDigit with
    | (a, [])              => Op.app (digitsToNat! a)
    | (a, '-' :: '>' :: b) => Op.replace a[0]! b[0]!
    | _                    => unreachable!

def parseOp : List Char → Op
  | '[' :: rest => parseBody rest.dropLast
  | _ => unreachable!


def parse (input : String) : List Op :=
  input.trimAscii.toString.splitOn " " |>.map String.toList |>.map parseOp

def toOct (n: Nat): Nat :=
  Nat.toDigits 8 n |> digitsToNat!

def sub (n : Nat) (d1 d2 : Char) : Nat :=
    Nat.toDigits 10 n
      |>.map (fun a => if a == d1 then d2 else a)
      |> digitsToNat!

def transform (n: Nat) (op: Op) : Nat :=
  let res := match op with
    | Op.oct => toOct n
    | Op.bksp => n / 10
    | Op.div a => n / a
    | Op.mul a => n * a
    | Op.app a => n * 10 + a
    | Op.replace a b => sub n a b
  res

def solve1 (depth: Nat) (ops : List Op) (cur: Nat)  : List Nat := Id.run do
  if depth <= 0 then
    return [cur]
  else
    let mut ans := []
    for op in ops do
      ans := ans ++ (solve1 (depth - 1) ops (transform cur op) )
    return ans.eraseDups


def part1 (ops : List Op) : Nat :=
  solve1 3 ops 0 |>.sum

def solve2 (ops : List Op)  : List Nat := Id.run do
  let mut ans := []
  let mut nxt := [0]
  
  while nxt.length > 0 do
    ans := ans ++ nxt
    let mut nnext := []
    for op in ops do
      for n in nxt do
        let nn := transform n op
        if nn < 10000 && ! (ans.contains nn) && ! (nnext.contains nn) then
          nnext := nnext ++ [nn]
    nxt := nnext
  return ans

def part2 (ops : List Op) : Nat :=
  solve2 ops |>.sum

def solution : Solution := .of parse part1 part2


#examples part1
  "day05" => 4268

#examples part2
  "day05" => 35332647

end Aoc.Day05
