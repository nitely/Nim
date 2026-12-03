# `nim ns` builds a module with errors, and its importers on it, instead of
# leaving them to be compiled from source in every query. `chk` reports the
# errors `nim m` kept for it, as the module is loaded from its NIF.

import ns2kepterr

discard kept()

discard """
$nimsuggest2 $file
!copy fixtures/mns2kepterr.nim ns2kepterr.nim
>changed $file
>chk $file:0:0
chk;;skUnknown;;;;Hint;;???;;0;;-1;;">> (toplevel): import(dirty): tests/tns2_kept_errors.nim [Processing]";;0
chk;;skUnknown;;;;Hint;;???;;0;;-1;;"> (toplevel): import: tests/ns2kepterr.nim [Processing]";;0
chk;;skUnknown;;;;Error;;*/ns2kepterr.nim;;4;;18;;"type mismatch: got \'string\' for \'\"not an int\"\' but expected \'int\'";;0
!del ns2kepterr.nim
"""
