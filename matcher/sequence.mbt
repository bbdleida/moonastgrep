///|
fn MatchState::bind_many(
  self : MatchState,
  name : String?,
  nodes : Array[@tree.Node],
) -> Bool raise MatchError {
  guard name is Some(key) else { return true }
  if self.bindings.get(key) is Some(Many(existing)) {
    if existing.length() != nodes.length() {
      return false
    }
    for i in 0..<nodes.length() {
      if !self.same_structure(existing[i], nodes[i]) {
        return false
      }
    }
    return true
  }
  self.bindings[key] = Many(nodes.copy())
  self.order.push(key)
  true
}

///|
fn comma_list(kind : String) -> Bool {
  match kind {
    "arguments"
    | "argument_list"
    | "formal_parameters"
    | "parameters"
    | "parameter_list" => true
    _ => false
  }
}

///|
fn MatchState::matches_children(
  self : MatchState,
  kind : String,
  pattern : ReadOnlyArray[@pattern.Shape],
  nodes : Array[@tree.Node],
  strictness : Strictness,
  depth : Int32,
) -> Bool raise MatchError {
  let forms = pattern.iter().to_array()
  if comma_list(kind) && forms.any(form => form is @pattern.Multiple(_)) {
    // Delimiters separate the list elements, including a splice of length zero.
    let forms = forms.filter(form => !(form is @pattern.Exact(kind=",", ..)))
    let nodes = nodes.filter(node => node.is_named() || node.kind() != ",")
    return self.sequence_from(forms, nodes, strictness, depth, 0, 0)
  }
  self.sequence_from(forms, nodes, strictness, depth, 0, 0)
}

///|
fn MatchState::sequence_from(
  self : MatchState,
  pattern : Array[@pattern.Shape],
  nodes : Array[@tree.Node],
  strictness : Strictness,
  depth : Int32,
  from_form : Int32,
  from_node : Int32,
) -> Bool raise MatchError {
  if depth > 256 {
    raise PatternDepthLimit
  }
  let mut pi = from_form
  let mut ni = from_node
  while pi < pattern.length() {
    if pattern[pi] is @pattern.Multiple(name) {
      let capture : Array[@tree.Node] = []
      for end in ni..<=nodes.length() {
        self.spend()
        let checkpoint = self.order.length()
        if self.bind_many(name, capture) &&
          self.sequence_from(pattern, nodes, strictness, depth + 1, pi + 1, end) {
          return true
        }
        self.rollback(checkpoint)
        if end < nodes.length() && nodes[end].is_named() {
          capture.push(nodes[end])
        }
      }
      return false
    }
    if ni == nodes.length() {
      return false
    }
    let node = nodes[ni]
    if self.matches_node(pattern[pi], node, strictness, depth) {
      pi += 1
    } else if strictness == Cst || node.is_named() {
      return false
    }
    ni += 1
  }
  while ni < nodes.length() {
    self.spend()
    if strictness == Cst || nodes[ni].is_named() {
      return false
    }
    ni += 1
  }
  true
}
