///|
test "invalid grammar, unrelated top-level nodes and root ellipsis are rejected" {
  for input in ["", "call(", "a(); b()", "$$$N", "f($X, $$$X)"] {
    try @pattern.compile(@lang.JavaScript, input) catch {
      @pattern.InvalidPattern(_) => ()
    } noraise {
      _ => fail("invalid pattern accepted")
    }
  }
}
