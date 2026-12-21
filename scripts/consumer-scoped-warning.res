@warning("-111")
let detailsUrl = (original: WebAPI.URL.t) => {
  let copy = WebAPI.URL.make(~url=original.href)
  copy.hash = "#details"
  copy
}

let original = WebAPI.URL.make(~url="https://example.com/")
let copy = detailsUrl(original)
assert(copy.href == "https://example.com/#details")
assert(original.hash == "")
