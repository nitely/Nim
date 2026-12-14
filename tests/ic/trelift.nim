discard """
  description: '''IC: a generic instance with lambdas to lift is the same in each module that a codegen batch emits it into'''
"""

#? metamorphic

# `get` has a `typedesc` param, so no module is the home of its instance: it is
# emitted into each module that uses it. The merge stage keeps the copy of the
# module that sorts first, `c1`, which is generated after `c2`. Lambda lifting
# works only once per routine, so the copies have to come from the same lift.

#!FILE z.nim
type R* = object

# the env of `f` is only known from the `up` field of the env of `it`
proc viaIter*(T: typedesc[R]): int =
  proc g(): int {.closure.} = 1
  proc f(): int =
    iterator it(): int {.closure.} =
      yield g()
    let i = it
    i()
  f()

# the outermost routine has to create its env in each copy
proc viaProc*(T: typedesc[R]): int =
  let x = 1
  proc f(): int = x
  f()

proc captures*(T: typedesc[R]; s: string): string =
  var x = @[s]
  proc g(): string = x[0] & "!"
  proc f(): string =
    let y = s & "?"
    iterator it(): string {.closure.} =
      x.add y
      yield g() & x[^1]
    let i = it
    i()
  f()

proc all*(s: string): string = $R.viaIter() & $R.viaProc() & R.captures(s)
#!FILE c1.nim
import z
proc c1*(): string = $R.viaIter() & $R.viaProc() & R.captures("c1")
#!FILE c2.nim
import z
proc c2*(): string = $R.viaIter() & $R.viaProc() & R.captures("c2")
#!FILE c3.nim
import z
proc c3*(): string = $R.viaIter() & $R.viaProc() & R.captures("c3")
#!FILE main.nim
import c3, c2, c1
echo c1(), " ", c2(), " ", c3()
#!STEP expect: 11c1!c1? 11c2!c2? 11c3!c3?
