///|
#derive(Debug, Eq)
pub(all) suberror MatchError {
  SearchLimit(Int32)
  PatternDepthLimit
}

///|
/// Smart permits extra anonymous target tokens. Cst compares every token.
#derive(Debug, Eq)
pub(all) enum Strictness {
  Smart
  Cst
}

///|
#derive(Debug, Eq, ToJson)
pub(all) struct CapturedNode {
  kind : String
  range : @tree.TextRange
  text : String
}

///|
#derive(Debug, Eq, ToJson)
pub(all) struct Capture {
  name : String
  multiple : Bool
  nodes : Array[CapturedNode]
}

///|
#derive(Debug, Eq, ToJson)
pub(all) struct Match {
  range : @tree.TextRange
  text : String
  captures : Array[Capture]
}

///|
priv struct MatchState {
  limit : Int32
  mut remaining : Int32
  bindings : Map[String, @tree.Node]
  order : Array[String]
}

///|
fn MatchState::new(limit : Int32) -> MatchState {
  { limit, remaining: limit, bindings: Map([]), order: [], }
}

///|
fn MatchState::spend(self : MatchState) -> Unit raise MatchError {
  if self.remaining <= 0 {
    raise SearchLimit(self.limit)
  }
  self.remaining -= 1
}

///|
fn MatchState::rollback(self : MatchState, size : Int32) -> Unit {
  while self.order.length() > size {
    self.bindings.remove(self.order.pop().unwrap())
  }
}

///|
fn describe(node : @tree.Node) -> CapturedNode {
  { kind: node.kind(), range: node.range(), text: node.text(), }
}

///|
fn MatchState::result(self : MatchState, node : @tree.Node) -> Match {
  let captures = self.order.map(name => {
    let value = self.bindings[name]
    { name, multiple: false, nodes: [describe(value)], }
  })
  { range: node.range(), text: node.text(), captures, }
}
