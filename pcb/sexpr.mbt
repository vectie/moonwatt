///|
/// Invalid syntax, unsupported coordinates, or an ambiguous investigation.
#derive(Debug)
pub suberror InvestigationError {
  Invalid(String)
}

///|
priv struct Span {
  start : Int32
  end : Int32
  line : Int32
  column : Int32
}

///|
priv struct Node {
  atom : String?
  quoted : Bool
  children : Array[Node]
  span : Span
}

///|
priv struct Reader {
  text : String
  mut pos : Int32
  mut line : Int32
  mut column : Int32
  mut nodes : Int32
}

///|
fn Reader::bad(self : Reader, message : String) -> InvestigationError {
  Invalid(
    "\{message} at line \{self.line}, column \{self.column} (UTF-16 offset \{self.pos})",
  )
}

///|
fn Reader::advance(self : Reader) -> Unit {
  if self.text[self.pos] == '\n' {
    self.line += 1
    self.column = 1
  } else {
    self.column += 1
  }
  self.pos += 1
}

///|
fn Reader::space(self : Reader) -> Unit {
  while self.pos < self.text.length() {
    let c = self.text[self.pos]
    if c == ';' {
      while self.pos < self.text.length() && self.text[self.pos] != '\n' {
        self.advance()
      }
    } else if c <= ' ' {
      self.advance()
    } else {
      break
    }
  }
}

///|
fn Reader::read(self : Reader, depth : Int32) -> Node raise InvestigationError {
  self.space()
  if depth > 128 || self.nodes >= 2000000 {
    raise self.bad("S-expression resource limit exceeded")
  }
  if self.pos >= self.text.length() {
    raise self.bad("Unexpected end of input")
  }
  self.nodes += 1
  let start = self.pos
  let line = self.line
  let column = self.column
  let children = []
  let mut atom = None
  let mut quoted = false
  match self.text[self.pos] {
    '(' => {
      self.advance()
      self.space()
      while self.pos < self.text.length() && self.text[self.pos] != ')' {
        children.push(self.read(depth + 1))
        self.space()
      }
      if self.pos >= self.text.length() {
        raise self.bad(
          "Unclosed list starting at line \{line}, column \{column}",
        )
      }
      self.advance()
    }
    ')' => raise self.bad("Unexpected closing parenthesis")
    '"' => {
      quoted = true
      self.advance()
      let out = StringBuilder()
      let mut closed = false
      let mut chunk_start = self.pos
      while self.pos < self.text.length() {
        let c = self.text[self.pos]
        if c == '"' {
          out.write_string(self.text[chunk_start:self.pos].to_owned())
          self.advance()
          closed = true
          break
        }
        if c == '\\' {
          out.write_string(self.text[chunk_start:self.pos].to_owned())
          self.advance()
          if self.pos >= self.text.length() {
            raise self.bad("Unfinished escape")
          }
          let decoded = match self.text[self.pos] {
            '"' => '"'
            '\\' => '\\'
            'n' => '\n'
            'r' => '\r'
            't' => '\t'
            _ => raise self.bad("Unsupported string escape")
          }
          out.write_char(decoded)
          self.advance()
          chunk_start = self.pos
          continue
        }
        self.advance()
      }
      if !closed {
        raise self.bad("Unclosed quoted string")
      }
      atom = Some(out.to_string())
    }
    _ => {
      while self.pos < self.text.length() {
        let c = self.text[self.pos]
        if c <= ' ' || c == '(' || c == ')' || c == ';' {
          break
        }
        if c == '"' {
          raise self.bad("Quote inside unquoted atom")
        }
        self.advance()
      }
      atom = Some(self.text[start:self.pos].to_owned())
    }
  }
  { atom, quoted, children, span: { start, end: self.pos, line, column, }, }
}

///|
fn parse(text : String) -> Node raise InvestigationError {
  if text.length() > 64 * 1024 * 1024 {
    raise Invalid("Input exceeds 64 Mi UTF-16 code units")
  }
  let reader = Reader::{ text, pos: 0, line: 1, column: 1, nodes: 0, }
  if text.length() > 0 && text[0] == '\u{feff}' {
    reader.advance()
  }
  let node = reader.read(0)
  reader.space()
  if reader.pos != text.length() {
    raise reader.bad("Trailing input")
  }
  node
}

///|
fn Node::word(self : Node, index : Int32) -> String {
  match self.children.get(index) {
    Some(n) => n.atom.unwrap_or("")
    None => ""
  }
}

///|
fn Node::tag(self : Node) -> String {
  self.word(0)
}

///|
fn Node::fields(self : Node, tag : String) -> Array[Node] {
  self.children.filter(n => n.tag() == tag)
}

///|
fn Node::field(self : Node, tag : String) -> Node? {
  self.children.iter().filter(n => n.tag() == tag).next()
}

///|
fn Node::value(self : Node, tag : String) -> String {
  self.field(tag).map(n => n.word(1)).unwrap_or("")
}

///|
fn Node::required(self : Node, tag : String) -> Node raise InvestigationError {
  self
  .field(tag)
  .unwrap_or_else(() => {
    raise Invalid("Missing \{tag} in \{self.tag()} at line \{self.span.line}")
  })
}

///|
fn Span::json(self : Span) -> Json {
  {
    "start_utf16": self.start,
    "end_utf16_exclusive": self.end,
    "line": self.line,
    "column_utf16": self.column,
  }
}

///|
fn Node::json(self : Node) -> Json {
  self.json_bounded({ remaining: 256, })
}

///|
priv struct EvidenceBudget {
  mut remaining : Int32
}

///|
fn Node::json_bounded(self : Node, budget : EvidenceBudget) -> Json {
  if budget.remaining <= 0 {
    return {
      "omitted": true,
      "reason": "response budget; retrieve original source using span",
      "span": self.span.json(),
    }
  }
  budget.remaining -= 1
  match self.atom {
    Some(value) =>
      if value.length() <= 2048 {
        { "value": value, "quoted": self.quoted, "span": self.span.json() }
      } else {
        {
          "omitted": true,
          "reason": "atom exceeds 2048 UTF-16 units",
          "span": self.span.json(),
        }
      }
    None => {
      let items = []
      for child in self.children {
        if budget.remaining <= 0 {
          break
        }
        items.push(child.json_bounded(budget))
      }
      {
        "items": items,
        "total_items": self.children.length(),
        "omitted_items": self.children.length() - items.length(),
        "span": self.span.json(),
      }
    }
  }
}
