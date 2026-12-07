import Aoc
-- One import per day, for example:
import Days.Day01
import Days.Day02
import Days.Day03
import Days.Day04
import Days.Day05
import Days.Day06
import Days.Day07

open Aoc

/-- One line per day, for example `(1, Day01.solution)`. -/
def days : List (Nat × Solution) := [
  (1, Day01.solution),
  (2, Day02.solution),
  (3, Day03.solution),
  (4, Day04.solution),
  (5, Day05.solution),
  (6, Day06.solution),
  (7, Day07.solution),
]

def main (args : List String) : IO UInt32 :=
  cli days args
