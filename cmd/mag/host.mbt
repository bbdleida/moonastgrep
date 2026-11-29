///|
#cfg(target="js")
fn command_args() -> ArrayView[String] {
  // Node includes both its executable and the generated JavaScript path.
  @env.args()[2:]
}

///|
#cfg(target="native")
fn command_args() -> ArrayView[String] {
  @env.args()[1:]
}
