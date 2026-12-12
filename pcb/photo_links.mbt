///|
/// Check the entire proposed graph first. Rejecting only the last link
/// would make the result depend on the order of annotations.
priv struct DrawnLink {
  index : Int32
  a : Int32
  b : Int32
  claim : Json
}

///|
fn source_report(
  c : Copper,
  net : String,
  cache : Map[String, Json],
) -> Json raise InvestigationError {
  if cache.get(net) is Some(r) {
    return r
  }
  let r = c.continuity(net)
  cache[net] = r
  r
}

///|
fn disputed_group(
  anchors : Array[Json],
  source : Copper?,
  cache : Map[String, Json],
) -> String raise InvestigationError {
  let owners : Map[String, Bool] = Map([])
  let nets : Map[String, Bool] = Map([])
  for anchor in anchors {
    let id = string_field(anchor, "owner")
    if id == "" {
      continue
    }
    if owners.contains(id) {
      return "Two marks refer to the same physical land."
    }
    owners[id] = true
    let net = string_field(anchor, "net")
    if net != "" {
      nets[net] = true
    }
  }
  if nets.length() > 1 {
    return "The proposed group joins different source nets."
  }
  for anchor in anchors {
    match string_field(anchor, "status") {
      "identity conflict" | "source land changed" =>
        return "A mark disagrees with its registered source land."
      "unbound" | "ambiguous" =>
        return "Source identity is unresolved. Check the revision and registration."
      _ => ()
    }
  }
  guard source is Some(c) &&
    nets.keys().collect() is [net] &&
    owners.length() >= 2 else {
    return ""
  }
  let r = property(source_report(c, net, cache), "result")
  let ids = anchors
    .filter(a => string_field(a, "net") == net)
    .map(a => string_field(a, "owner"))
  if ids.length() < 2 {
    return ""
  }
  for island in array_property(r, "islands") {
    let members = array_property(island, "pad_owners")
    if ids.all(id => members.contains(Json::string(id))) {
      return ""
    }
  }
  if string_field(r, "status") == "disconnected" {
    "The matched lands lie on separate saved copper islands."
  } else {
    "A shared source island could not be established. Inspect geometry coverage."
  }
}

///|
fn review_drawn_links(
  links : Array[DrawnLink],
  parents : Array[Int32],
  nodes : Array[Json],
  source : Copper?,
  cache : Map[String, Json],
  accepted : Array[Json],
) -> Array[Json] raise InvestigationError {
  let proposed = parents.copy()
  for link in links {
    ignore(join(proposed, link.a, link.b))
  }
  let groups : Map[Int32, Array[DrawnLink]] = Map([])
  for link in links {
    groups.get_or_init(root(proposed, link.a), () => []).push(link)
  }
  let conflicts : Array[Json] = []
  for group, items in groups {
    let anchors = []
    for i, node in nodes {
      if root(proposed, i) == group {
        anchors.push(property(node, "source_match"))
      }
    }
    let reason = disputed_group(anchors, source, cache)
    for link in items {
      if reason == "" {
        ignore(join(parents, link.a, link.b))
        accepted.push(link.claim)
      } else {
        conflicts.push({
          "trace_index": link.index,
          "reason": reason,
          "anchors": anchors,
          "claim": link.claim,
        })
      }
    }
  }
  conflicts
}
