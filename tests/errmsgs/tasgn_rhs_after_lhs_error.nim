discard """
  cmd: "nim check --hints:off $file"
  errormsg: ""
  nimout: '''
tasgn_rhs_after_lhs_error.nim(18, 3) Error: undeclared identifier: 'undeclaredThing'
tasgn_rhs_after_lhs_error.nim(18, 18) Error: '' cannot be assigned to
'''
"""

# When the left side of an assignment is in error, the right side was never
# checked, yet the effects pass (sempass2) still walked it: its `try` had an
# `except ValueError as e` whose type was still an identifier, which failed an
# assertion in `nim check` and crashed nimsuggest (built with assertions off).

import std/strutils

proc f() =
  undeclaredThing.port =
    try:
      parseInt("1")
    except ValueError as e:
      0

f()
