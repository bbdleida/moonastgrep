///|
priv suberror CliError {
  UsageError(String)
  FileError(path~ : String, reason~ : String)
}

///|
priv struct Options {
  language : @lang.Language
  pattern : String
  paths : Array[String]
  json : Bool
}

///|
priv enum Command {
  Help
  Run(Options)
}

///|
fn parse_options(args : ArrayView[String]) -> Command raise CliError {
  guard args.get(0) is Some(command) else {
    raise UsageError("a command is required")
  }
  if command == "--help" || command == "-h" {
    return Help
  }
  if command != "run" {
    raise UsageError("unknown command " + command)
  }
  let mut pattern = None
  let mut language = None
  let paths : Array[String] = []
  let mut json = false
  let mut positional = false
  let mut i = 1
  while i < args.length() {
    let arg = args[i]
    i += 1
    if positional {
      paths.push(arg)
      continue
    }
    match arg {
      "--help" | "-h" => return Help
      "--" => positional = true
      "--json" => json = true
      "-p" | "--pattern" => {
        guard args.get(i) is Some(value) else {
          raise UsageError("missing value for " + arg)
        }
        if pattern is Some(_) {
          raise UsageError("pattern was specified more than once")
        }
        pattern = Some(value)
        i += 1
      }
      "-l" | "--lang" => {
        guard args.get(i) is Some(value) else {
          raise UsageError("missing value for " + arg)
        }
        if language is Some(_) {
          raise UsageError("language was specified more than once")
        }
        language = Some(
          @lang.Language::from_name(value) catch {
            @lang.UnknownLanguage(name) =>
              raise UsageError("unknown language " + name)
          },
        )
        i += 1
      }
      _ if arg.has_prefix("-") => raise UsageError("unknown option " + arg)
      _ => paths.push(arg)
    }
  }
  guard pattern is Some(pattern) else {
    raise UsageError("a pattern is required")
  }
  guard language is Some(language) else {
    raise UsageError("a language is required")
  }
  Run({
    language,
    pattern,
    paths: if paths.is_empty() {
      ["."]
    } else {
      paths
    },
    json,
  })
}
