# A NIF is rebuilt when the body of an import it ran at compile time changed
# after it was written, even if that import's interface did not. `qzmimpl` does
# not compile with the new body of `depValue`: `nim ns` rebuilds `qzdimpl`, and
# `qzmimpl` with its errors. `highlight` answers from their fresh NIFs (two
# results) instead of compiling (the def twice).

import qzmimpl

proc shout(s: string): string = s & "!"

discard shout($midValue)

discard """
$nimsuggest2 $file
!copy fixtures/mns2implgen_v1.nim qzdimpl.nim
!copy fixtures/mns2implmid.nim qzmimpl.nim
>changed $file
!copy fixtures/mns2implgen_v2.nim qzdimpl.nim
>highlight $file:11:9
def;;skProc;;tns2_stale_impl.shout;;proc (s: string): string{.noSideEffect, gcsafe, raises: <inferred> [].};;$file;;9;;5;;""
use;;skProc;;tns2_stale_impl.shout;;proc (s: string): string{.noSideEffect, gcsafe, raises: <inferred> [].};;$file;;11;;8;;""
!del qzdimpl.nim
!del qzmimpl.nim
"""
