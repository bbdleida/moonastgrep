///|
/// Finds distinct matching ranges in the source, ordered by byte offset.
/// Nested matches with different ranges are included.
pub fn find_all(
  source : StringView,
  pattern : @pattern.Compiled,
  strictness~ : Strictness = Smart,
  max_steps~ : Int32 = 1_000_000,
) -> Array[Match] raise MatchError {
  let root = pattern.language().parse(source) catch {
      _ => raise SourceParseError
    }
  let shape = pattern.root()
  let state = MatchState::new(max_steps)
  let stack = [root]
  let matches : Array[Match] = []
  let ranges : Map[(Int32, Int32), Bool] = Map([])
  while stack.pop() is Some(node) {
    state.spend()
    let children = node.children()
    for i = children.length() - 1; i >= 0; i = i - 1 {
      stack.push(children[i])
    }
    if shape is @pattern.Exact(kind~, ..) && kind != node.kind() {
      continue
    }
    if state.matches_node(shape, node, strictness, 0) {
      let range = node.range()
      let key = (range.start_byte, range.end_byte)
      if !ranges.contains(key) {
        matches.push(state.result(node))
        ranges[key] = true
      }
    }
    state.rollback(0)
  }
  matches.sort_by((a, b) => {
    let order = a.range.start_byte.compare(b.range.start_byte)
    if order == 0 {
      b.range.end_byte.compare(a.range.end_byte)
    } else {
      order
    }
  })
  matches
}
