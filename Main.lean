import Aoc

import Days.Day01
import Days.Day02
import Days.Day03
import Days.Day04
import Days.Day05
import Days.Day06
import Days.Day07
import Days.Day08

open Aoc

def days : List (Nat × Solution) := [
  (1, Day01.solution),
  (2, Day02.solution),
  (3, Day03.solution),
  (4, Day04.solution),
  (5, Day05.solution),
  (6, Day06.solution),
  (7, Day07.solution),
  (8, Day08.solution),
]

def main (args : List String) : IO UInt32 :=
  cli days args
