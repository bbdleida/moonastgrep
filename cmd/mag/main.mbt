///|
let usage : String =
  #|Usage: mag run -p <pattern> -l <js|ts|python|go|rust> [--json] [paths...]
  #|Directories are searched recursively. The default path is the working directory.

///|
#derive(ToJson)
priv struct Finding {
  path : String
  range : @tree.TextRange
  text : String
  captures : Array[@matcher.Capture]
}

///|
fn run_search(options : Options) -> Bool raise CliError {
  let compiled = @pattern.compile(options.language, options.pattern) catch {
    @pattern.InvalidPattern(message) =>
      raise UsageError("invalid pattern: " + message)
  }
  let findings : Array[Finding] = []
  for path in collect_files(options.paths, options.language) {
    let source = read_source(path)
    let matches = @matcher.find_all(source, compiled) catch {
      @matcher.SearchLimit(limit) =>
        raise FileError(path~, reason="search exceeded \{limit} steps")
      @matcher.PatternDepthLimit =>
        raise FileError(path~, reason="pattern nesting limit exceeded")
      @matcher.SourceParseError =>
        raise FileError(path~, reason="language parser unavailable")
    }
    for hit in matches {
      findings.push({
        path,
        range: hit.range,
        text: hit.text,
        captures: hit.captures,
      })
    }
  }
  if options.json {
    println(ToJson::to_json(findings).stringify())
  } else {
    for hit in findings {
      let row = hit.range.start.row + 1
      let column = hit.range.start.column + 1
      println("\{hit.path}:\{row}:\{column}: \{hit.text}")
    }
  }
  !findings.is_empty()
}

///|
fn main {
  let args = @env.args()
  try parse_options(args[1:]) catch {
    UsageError(message) => {
      eprintln("mag: " + message)
      eprintln(usage)
      @env.exit(2)
    }
    FileError(path~, reason~) => {
      eprintln("mag: \{path}: \{reason}")
      @env.exit(2)
    }
  } noraise {
    Help => println(usage)
    Run(options) =>
      try run_search(options) catch {
        UsageError(message) => {
          eprintln("mag: " + message)
          @env.exit(2)
        }
        FileError(path~, reason~) => {
          eprintln("mag: \{path}: \{reason}")
          @env.exit(2)
        }
      } noraise {
        true => ()
        false => @env.exit(1)
      }
  }
}
