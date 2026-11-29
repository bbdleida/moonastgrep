///|
pub using @lang {type Language}

///|
pub using @matcher {
  type Capture,
  type CapturedNode,
  type Match,
  type Strictness,
}

///|
pub using @tree {type Position, type TextRange}

///|
#derive(Debug, Eq)
pub(all) suberror MagError {
  InvalidPattern(String)
  SearchLimit(Int32)
  PatternDepthLimit
  SourceParseError
}

///|
/// Compiles a pattern and returns matching ranges and captures in one source.
pub fn find_all(
  source : StringView,
  language : @lang.Language,
  pattern : StringView,
  strictness~ : @matcher.Strictness = @matcher.Smart,
  max_steps~ : Int32 = 1_000_000,
) -> Array[@matcher.Match] raise MagError {
  let compiled = @pattern.compile(language, pattern) catch {
    @pattern.InvalidPattern(message) => raise InvalidPattern(message)
  }
  @matcher.find_all(source, compiled, strictness~, max_steps~) catch {
    @matcher.SearchLimit(limit) => raise SearchLimit(limit)
    @matcher.PatternDepthLimit => raise PatternDepthLimit
    @matcher.SourceParseError => raise SourceParseError
  }
}
