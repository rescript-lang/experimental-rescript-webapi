let performance = WebAPI.DomGlobal.performance
let markName = "rescript-webapi-418-performance-entry"

Performance.clearMarks(performance, ~markName)
let _ = Performance.mark(performance, ~markName)
let entries = Performance.getEntriesByName(performance, ~name=markName, ~type_="mark")
assert(Array.length(entries) == 1)

switch entries[0] {
| None => assert(false)
| Some(entry) =>
  assert(entry.name == markName)
  assert(entry.entryType == "mark")
}

let marks = Performance.getEntriesByType(performance, "mark")
let found = ref(false)

Array.forEach(marks, entry =>
  if entry.name == markName {
    found := true
  }
)

assert(found.contents)
Performance.clearMarks(performance, ~markName)
assert(Array.length(Performance.getEntriesByName(performance, ~name=markName)) == 0)
