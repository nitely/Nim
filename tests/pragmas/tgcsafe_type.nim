discard """
  action: "run"
"""

# bug #26844: `gcsafe` only means something for procs. On another type it must not
# make the type different from an equal one.

type
  Pair {.gcsafe.} = (int, string)
  Ints {.gcsafe.} = seq[int]

proc count[T](x: T): int =
  var n {.global.} = 0
  inc n
  result = n

block sameInstance:
  doAssert count(default(Pair)) == 1
  doAssert count(default((int, string))) == 2
  doAssert count(default(Ints)) == 1
  doAssert count(default(seq[int])) == 2

block procParam:
  proc run(p: proc (x: (int, string)): int): int = p((1, "a"))
  proc callback(x: Pair): int = x[0]
  doAssert run(callback) == 1

block procResult:
  proc run(p: proc (): (int, string)): int = p()[0]
  proc callback(): Pair = (1, "a")
  doAssert run(callback) == 1

block closureIterator:
  iterator it(): Pair {.closure.} = yield (1, "a")
  let i: iterator (): (int, string) = it
  for x in i(): doAssert x == (1, "a")

block forwardDeclaration:
  proc f(x: Pair): int
  proc g(): int = f((1, "a"))
  proc f(x: (int, string)): int = x[0]
  doAssert g() == 1

block inheritance:
  type
    Gen[E] = ref object of RootObj
      e: E
    Derived = ref object of Gen[(int, string)]
  proc take(x: Gen[Pair]): int = x.e[0]
  doAssert take(Derived(e: (1, "a"))) == 1

block genericType:
  type GenericPair[T] {.gcsafe.} = (T, string)
  proc run(p: proc (x: (int, string)): int): int = p((1, "a"))
  proc callback(x: GenericPair[int]): int = x[0]
  doAssert run(callback) == 1

block procType:
  type Callback {.gcsafe.} = proc (x: int) {.nimcall.}
  var global = @[1]
  proc unsafe(x: int) = global.add x
  proc safe(x: int) = discard
  var c: Callback
  doAssert compiles((c = safe))
  doAssert not compiles((c = unsafe))
