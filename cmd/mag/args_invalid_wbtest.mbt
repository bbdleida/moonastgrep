///|
test "invalid CLI input reports an option error" {
  for
    args in [
      [],
      ["unknown"],
      ["run", "-p"],
      ["run", "-p", "f()", "-l", "invalid"],
      ["run", "--other"],
    ] {
    try parse_options(args[:]) catch {
      UsageError(_) => ()
      FileError(..) => fail("unexpected runtime error")
    } noraise {
      _ => fail("invalid CLI options accepted")
    }
  }
}
