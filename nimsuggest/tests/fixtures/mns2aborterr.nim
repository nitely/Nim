# Imported by `tns2_aborted_errors.nim`. The error in `badConst` aborts that
# statement's semcheck, not the rest of the module's.
type Kept* = object
  x*: int

const badConst* = undeclaredThing + 1

proc after*(k: Kept): int = k.x
