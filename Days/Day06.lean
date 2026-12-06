import Aoc.Basic
import Std.Data.HashSet.Basic
import Std.Data.HashMap.Basic

namespace Aoc.Day06


def parseLine (line: String) : Nat × List Nat :=
  let as := line.splitOn "-"
  (as[0]!.toNat!, as[1]! |>.splitOn "," |>.map String.toNat!)

def parse (input : String) : List (Nat × List Nat) :=
  lines input |>.map parseLine


def solve1 (graph : List (Nat × List Nat)) : Nat := Id.run do
  let mut rg : Std.HashMap Nat (List Nat) := {}
  for (a, edges) in graph do
    rg := rg.insert a ((rg.getD a []) ++ edges)
    for b in edges do
      rg := rg.insert b (rg.getD b [] ++ [a])
  let mut que := []
  for (a, edges) in rg do
    if edges.length == 2 then
      que := que ++ [a]
  let mut seen: Std.HashSet Nat := {}
  for a in que do
    seen := seen.insert a
  let mut front := 0
  while front < que.length do
    let cur := que[front]!
    front := front + 1
    for b in rg.get! cur do
      if !(seen.contains b) then
        que := que ++ [b]
        seen := seen.insert b
  que.getLast!
  


def part1 (graph : List (Nat × List Nat)) : Nat :=
  solve1 graph


def rotate (cc: List (Nat × Nat)) : List (Nat × Nat) :=
  let mx := cc |>.map (fun (a, _) => a) |>.foldl Nat.max 0
  cc |>.map (fun (a, b) => (b, mx - a))

def reflect (cc: List (Nat × Nat)) : List (Nat × Nat) :=
  let mx := cc |>.map (fun (a, _) => a) |>.foldl Nat.max 0
  cc |>.map (fun (a, b) => (mx - a, b))

def solve2 (sources: List (Nat × Nat × Nat)) (target: Nat) (graph : List (Nat × List Nat)) : Nat × Nat := Id.run do
  let mut rg : Std.HashMap Nat (List Nat) := {}
  for (a, edges) in graph do
    rg := rg.insert a ((rg.getD a []) ++ edges)
    for b in edges do
      rg := rg.insert b (rg.getD b [] ++ [a])
  let mut corner1 := 0
  for (a, edges) in rg do
    if edges.length == 2 then
      corner1 := a
      break
  let mut corner2 := corner1
  let mut que := [corner1]
  while (rg.get! corner2).length != 2 || corner1 == corner2 do
      for a in rg.get! corner2 do
        if (que.length == 1 || a != que[que.length - 2]!) && (rg.get! a).length <= 3 then
          que := que ++ [a]
          corner2 := a
          break
  let mut cc : Std.HashMap Nat (Nat × Nat) := {}
  let mut seen: Std.HashSet Nat := {}
  for x in [0:que.length] do
    let a := que[x]!
    seen := seen.insert a
    cc := cc.insert a (x, 0)
  let mut front := 0
  while front < que.length do
    let cur := que[front]!
    let (curx, cury) := cc.get! cur
    front := front + 1
    for b in rg.get! cur do
      if !(seen.contains b) then
        que := que ++ [b]
        seen := seen.insert b
        cc := cc.insert b (curx, cury + 1)
  let ps := (sources |>.map (fun a => a.fst)) ++ [target]
  let mut mapped := ps |>.map (fun x => cc.get! x)
  let OFFSET := 10000
  for i in [0:8] do
    let mx := mapped[0]!.fst + OFFSET - sources[0]!.snd.fst
    let my := mapped[0]!.snd + OFFSET - sources[0]!.snd.snd
    let mut poss := true
    for j in [1:3] do
      if !(sources[j]!.snd.fst + mx == mapped[j]!.fst + OFFSET && sources[j]!.snd.snd + my == mapped[j]!.snd + OFFSET) then
        poss := false
        break
    if poss then
      return (mapped[3]!.fst + OFFSET - mx, mapped[3]!.snd + OFFSET - my)
    if i == 4 then
      mapped := reflect mapped
    mapped := rotate mapped
  unreachable!
  
def part2 (graph : List (Nat × List Nat)) : String :=
  let (coords, target) := 
    if graph.length <= 10 then
      ([(1,11,20), (2,10,22), (3,12,20)], 7)
    else
      ([(1,47,30), (2,29,59), (3,56,35)], 2026)
  let (x, y) := solve2 coords target graph
  s!"{x},{y}"

def solution : Solution := .of parse part1 part2

#examples part1
  "day06" => 6

#examples part2
  "day06" => "12,22"

end Aoc.Day06
