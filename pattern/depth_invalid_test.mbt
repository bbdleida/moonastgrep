///|
test "deep patterns report the compile limit" {
  let expression = "(".repeat(280) + "x" + ")".repeat(280)
  try @pattern.compile(@lang.JavaScript, expression) catch {
    @pattern.InvalidPattern(reason) => assert_true(reason.contains("nesting"))
  } noraise {
    _ => fail("expected the nesting limit")
  }
}
