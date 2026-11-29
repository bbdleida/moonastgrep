///|
fn MatchState::same_structure(
  self : MatchState,
  a : @tree.Node,
  b : @tree.Node,
) -> Bool raise MatchError {
  let pending = [(a, b)]
  while pending.pop() is Some((left, right)) {
    self.spend()
    if left.kind() != right.kind() || left.is_named() != right.is_named() {
      return false
    }
    let lp = left.children()
    let rp = right.children()
    if lp.length() != rp.length() {
      return false
    }
    if lp.is_empty() && left.text() != right.text() {
      return false
    }
    for i in 0..<lp.length() {
      pending.push((lp[i], rp[i]))
    }
  }
  true
}

///|
fn MatchState::bind(
  self : MatchState,
  name : String?,
  node : @tree.Node,
) -> Bool raise MatchError {
  guard name is Some(key) else { return true }
  if self.bindings.get(key) is Some(previous) {
    return self.same_structure(previous, node)
  }
  self.bindings[key] = node
  self.order.push(key)
  true
}

///|
fn MatchState::matches_node(
  self : MatchState,
  pattern : @pattern.Shape,
  node : @tree.Node,
  strictness : Strictness,
  depth : Int32,
) -> Bool raise MatchError {
  self.spend()
  if depth > 256 {
    raise PatternDepthLimit
  }
  if node.has_error() {
    return false
  }
  let checkpoint = self.order.length()
  let matched = match pattern {
    @pattern.Single(name~, named_only~) =>
      (!named_only || node.is_named()) && self.bind(name, node)
    @pattern.Exact(kind~, leaf~, children~) =>
      if kind != node.kind() {
        false
      } else if leaf is Some(text) {
        node.text() == text && node.children().is_empty()
      } else {
        self.matches_sequence(children, node.children(), strictness, depth + 1)
      }
    @pattern.Multiple(_) => false
  }
  if !matched {
    self.rollback(checkpoint)
  }
  matched
}

///|
fn MatchState::matches_sequence(
  self : MatchState,
  pattern : ReadOnlyArray[@pattern.Shape],
  nodes : Array[@tree.Node],
  strictness : Strictness,
  depth : Int32,
) -> Bool raise MatchError {
  let mut next = 0
  for node in nodes {
    if next < pattern.length() &&
      self.matches_node(pattern[next], node, strictness, depth) {
      next += 1
    } else if strictness == Cst || node.is_named() {
      return false
    }
  }
  next == pattern.length()
}

///|
/// Tries a compiled pattern at one node.
pub fn match_node(
  pattern : @pattern.Compiled,
  node : @tree.Node,
  strictness~ : Strictness = Smart,
  max_steps~ : Int32 = 250_000,
) -> Match? raise MatchError {
  let state = MatchState::new(max_steps)
  if state.matches_node(pattern.root(), node, strictness, 0) {
    Some(state.result(node))
  } else {
    None
  }
}
