discard """
  output: '''
@[1] @["a"] @["local"]
false false false false
'''
"""

# Regression: a `compiles` check that fails discards the routine it checked,
# but the generic instances, lifted hooks and type instances created for a type
# local to that routine were still written to the module's NIF. They wrote the
# routine too, with a body that was never fully checked, and the backend
# generated it and crashed with a SIGSEGV on the unresolved `1.nope()`.

import mcompilesdead

proc id[T](x: T) = discard

proc local(): string =
  # A type local to a routine that the module does contain must keep its hooks.
  type Q = object
    s: seq[string]
  let q = Q(s: @["local"])
  $q.s

echo mk(1), " ", mk("a"), " ", local()

echo compiles((proc() =
  # generic instance
  type L = object
  id(L())
  1.nope()
)), " ", compiles((proc() =
  # lifted hooks
  type L = object
    s: string
  proc f(x: L): L = x
  discard f(L())
  1.nope()
)), " ", compiles((proc() =
  # type instance
  type L = object
    s: string
  var x: seq[L]
  x.add L()
  1.nope()
)), " ", compiles((proc() =
  # generic of another module, with a local type of its own
  type L = object
    s: string
  discard mk(L())
  1.nope()
))
