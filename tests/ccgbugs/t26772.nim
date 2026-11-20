discard """
  matrix: "--mm:refc; --mm:orc; --mm:arc"
  output: "ok"
"""

# bug #26772: an explicit `=sink`/`=copy` call inside a generic proc used to
# keep the assignment magic unresolved for trivial instantiation types (like
# int), so codegen produced `tgt_p0 = (*src_p1)` instead of
# `(*tgt_p0) = (*src_p1)`.

proc sinkInto[T](tgt, src: var T) =
  `=sink`(tgt, src)

proc copyInto[T](tgt, src: var T) =
  `=copy`(tgt, src)

block: # trivial type: the lifted hook is absent, the call must still assign
  var a = 1
  var b = 2
  sinkInto(a, b)
  doAssert a == 2
  var c = 1
  copyInto(c, b)
  doAssert c == 2

block: # managed type: the lifted hook must keep being called
  var a = "x"
  var b = "y"
  sinkInto(a, b)
  doAssert a == "y"
  var c = "x"
  var d = "z"
  copyInto(c, d)
  doAssert c == "z"
  doAssert d == "z"

block: # container type
  var a = @[1]
  var b = @[2]
  sinkInto(a, b)
  doAssert a == @[2]

block: # value parameter source
  proc sinkVal[T](tgt: var T; src: T) =
    `=sink`(tgt, src)
  var a = 1
  sinkVal(a, 7)
  doAssert a == 7

echo "ok"
