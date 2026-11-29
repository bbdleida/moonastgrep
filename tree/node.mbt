///|
pub fn Node::kind(self : Node) -> String {
  self.raw.kind()
}

///|
pub fn Node::is_named(self : Node) -> Bool {
  self.raw.is_named()
}

///|
pub fn Node::has_error(self : Node) -> Bool {
  self.raw.has_error() || self.raw.is_missing()
}

///|
pub fn Node::children(self : Node) -> Array[Node] {
  let cursor = self.raw.walk()
  self.raw.children(cursor).map(raw => { raw, source: self.source, }).to_array()
}
