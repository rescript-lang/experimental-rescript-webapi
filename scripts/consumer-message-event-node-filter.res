let defaultEvent: WebAPI.MessageEvent.t<Null.t<unit>> = WebAPI.MessageEvent.make(~type_="message")
let textEvent: WebAPI.MessageEvent.t<Null.t<string>> = WebAPI.MessageEvent.fromData(
  ~type_="message",
  ~eventInitDict={data: "hello", origin: "https://example.invalid"},
)
let optionEvent: WebAPI.MessageEvent.t<Null.t<option<string>>> =
  WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict={data: Some("hello")})
let unitEvent: WebAPI.MessageEvent.t<Null.t<unit>> =
  WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict={data: ()})
let _ = (optionEvent, unitEvent)
let filter: WebAPI.NodeFilter.t = {acceptNode: (_node: WebAPI.DOMTree.node) => 1}
let _ = (defaultEvent, textEvent, filter)
