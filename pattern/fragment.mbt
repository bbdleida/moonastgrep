///|
fn covering(root : @tree.Node, start : Int32, end : Int32) -> @tree.Node? {
  let mut current = root
  let mut exact = None
  for ;; {
    let range = current.range()
    if current.is_named() && range.start_byte == start && range.end_byte == end {
      exact = Some(current)
    }
    let mut next = None
    for child in current.children() {
      let range = child.range()
      if range.start_byte <= start && range.end_byte >= end {
        next = Some(child)
        break
      }
    }
    guard next is Some(child) else { return exact }
    current = child
  }
}

///|
fn parse_candidate(
  language : @lang.Language,
  input : Prepared,
) -> (@tree.Node, Int32)? raise PatternError {
  let root = language.syntax().parse(input.bytes) catch {
      _ => raise InvalidPattern("could not start the language parser")
    }
  if !root.has_error() && effective_root(root) is Some(node) {
    return Some((node, 0))
  }
  // Go and Rust expressions and statements are not always valid files.
  // Exact spans keep the surrounding declarations out of the compiled pattern.
  let contexts = match language {
    @lang.Go =>
      [
        ("package mag\nfunc __mag() {\n_ = ", "\n}\n"),
        ("package mag\nfunc __mag() {\n", "\n}\n"),
      ]
    @lang.Rust =>
      [("fn __mag() { let _ = ", ";\n}\n"), ("fn __mag() {\n", "\n}\n")]
    _ => []
  }
  let fragment = @utf8.decode_lossy(input.bytes[:], ignore_bom=true)
  for context in contexts {
    let (prefix, suffix) = context
    let wrapped = language.parse(prefix + fragment + suffix) catch {
      _ => raise InvalidPattern("could not start the language parser")
    }
    let start = prefix.length()
    let end = start + input.bytes.length()
    if !wrapped.has_error() && covering(wrapped, start, end) is Some(node) {
      return Some((node, start))
    }
  }
  None
}
