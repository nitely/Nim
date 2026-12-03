# An error that aborts the semcheck of a top-level statement (a `globalError`)
# loses that statement only: `nim ns` still builds the module and its NIF, with
# what is declared after the error, and this file on it. `highlight` answers
# from the NIFs (two results) instead of compiling (the def twice), and `def`
# finds the routine declared after the error.

import ns2aborterr

proc shout(s: string): string = s & "!"

discard shout($after(Kept(x: 1)))

discard """
$nimsuggest2 $file
!copy fixtures/mns2aborterr.nim ns2aborterr.nim
>changed $file
>highlight $file:11:9
def;;skProc;;tns2_aborted_errors.shout;;proc (s: string): string{.noSideEffect, gcsafe, raises: <inferred> [].};;$file;;9;;5;;""
use;;skProc;;tns2_aborted_errors.shout;;proc (s: string): string{.noSideEffect, gcsafe, raises: <inferred> [].};;$file;;11;;8;;""
>def $file:11:17
def;;skProc;;ns2aborterr.after;;proc (k: Kept): int{.noSideEffect, gcsafe, raises: <inferred> [].};;*/ns2aborterr.nim;;8;;5;;""
!del ns2aborterr.nim
"""
