discard """
  matrix: "--mm:orc; --mm:arc"
"""

# bug #26844: `Gen[Named]` and `Gen[(int, float)]` are different types that share
# one C type and one type info. The object of each needs its hooks.

type
  Handle = object
    id: int
  Named = tuple[a: int, b: float]

var destroyed: seq[int]

proc `=destroy`(x: Handle) =
  if x.id != 0: destroyed.add x.id

template check(expected: seq[int]) =
  doAssert destroyed == expected, $destroyed
  destroyed.setLen 0

type
  Base = ref object of RootObj
    handle: Handle
  Gen[E] = ref object of Base

proc create[E](id: int): Gen[E] =
  Gen[E](handle: Handle(id: id))

block pragmaAlias:
  type Alias {.gcsafe.} = (int, string)
  proc viaAlias = discard create[Alias](1)
  proc viaTuple = discard create[(int, string)](2)
  viaTuple()
  viaAlias()
  check @[2, 1]

block pragmaSeq:
  type Alias {.gcsafe.} = seq[int]
  proc viaAlias = discard create[Alias](1)
  proc viaSeq = discard create[seq[int]](2)
  viaSeq()
  viaAlias()
  check @[2, 1]

block gcsafeProc:
  proc viaSafe = discard create[proc (x: int) {.gcsafe.}](1)
  proc viaPlain = discard create[proc (x: int)](2)
  viaPlain()
  viaSafe()
  check @[2, 1]

block namedTuple:
  proc viaNamed = discard create[Named](1)
  proc viaTuple = discard create[(int, float)](2)
  viaTuple()
  viaNamed()
  check @[2, 1]

block viaNew:
  type GenNew[E] = ref object of Base
  proc createNew[E](id: int): GenNew[E] =
    new(result)
    result.handle = Handle(id: id)
  proc viaNamed = discard createNew[Named](1)
  proc viaTuple = discard createNew[(int, float)](2)
  viaTuple()
  viaNamed()
  check @[2, 1]

block refOfObject:
  type Obj[E] = object of RootObj
    handle: Handle
    e: E
  proc viaNamed =
    let x {.used.} = (ref Obj[Named])(handle: Handle(id: 1))
  proc viaTuple =
    let x {.used.} = (ref Obj[(int, float)])(handle: Handle(id: 2))
  viaTuple()
  viaNamed()
  check @[2, 1]

block genericHook:
  type Obj[E] = object of RootObj
    id: int
  proc `=destroy`[E](x: Obj[E]) =
    if x.id != 0: destroyed.add x.id
  proc viaNamed =
    let x {.used.} = (ref Obj[Named])(id: 1)
  proc viaTuple =
    let x {.used.} = (ref Obj[(int, float)])(id: 2)
  viaTuple()
  viaNamed()
  check @[2, 1]

block derived:
  type Derived[E] = ref object of Gen[E]
    e: E
  proc viaNamed =
    let x {.used.}: Base = Derived[Named](handle: Handle(id: 1))
  proc viaTuple =
    let x {.used.}: Base = Derived[(int, float)](handle: Handle(id: 2))
  viaTuple()
  viaNamed()
  check @[2, 1]

block container:
  type
    Inner[E] = ref object of Base
    Outer[E] = object
      s: seq[Inner[E]]
  proc viaNamed =
    let x {.used.} = Outer[Named](s: @[Inner[Named](handle: Handle(id: 1))])
  proc viaTuple =
    let x {.used.} = Outer[(int, float)](s: @[Inner[(int, float)](handle: Handle(id: 2))])
  viaTuple()
  viaNamed()
  check @[2, 1]

block compileTime:
  type
    Counted = object
      counter: ptr int
    GenCt[E] = ref object of RootObj
      c: Counted
  proc `=destroy`(x: Counted) =
    if x.counter != nil: inc x.counter[]
  proc run(): int =
    result = 0
    block: discard GenCt[Named](c: Counted(counter: addr result))
    block: discard GenCt[(int, float)](c: Counted(counter: addr result))
  static: doAssert run() == 2
