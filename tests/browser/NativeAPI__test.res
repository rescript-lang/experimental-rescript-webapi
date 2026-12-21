// The packed consumer checks warning 111 for these writes; Chromium checks their effects.
let url = WebAPI.URL.make(~url="/native", ~base="https://example.com")
assert(url->WebAPI.URL.toJSON == "https://example.com/native")
url.hash = "#details"
let publicUrl: WebAPI.URL.t = url
publicUrl.pathname = "/updated"
assert(publicUrl === url)
assert(url.href == "https://example.com/updated#details")
assert(publicUrl->WebAPI.URL.toJSON == url.href)

let init: WebAPI.Response.responseInit = {status: 201}
let response = WebAPI.Response.fromString("body", ~init)
let body: Null.t<WebAPI.ReadableStream.t<Uint8Array.t>> = response.body
assert(response.status == 201 && body != Null)

let element = WebAPI.DomGlobal.document->WebAPI.Document.createElement("canvas")

switch element->WebAPI.HTMLCanvasElement.classify {
| None => assert(false)
| Some(canvas) =>
  canvas.width = 40
  canvas.height = 20
  canvas.id = "preview"
  let base: WebAPI.HTMLElement.t = canvas->WebAPI.HTMLCanvasElement.asHTMLElement
  assert((canvas :> WebAPI.HTMLElement.t) === base)
  assert(base.id == "preview" && canvas.width == 40 && canvas.height == 20)
  assert(canvas->WebAPI.HTMLCanvasElement.asElement === element)
  assert(canvas->WebAPI.HTMLCanvasElement.asNode === element->WebAPI.Element.asNode)
  assert(canvas->WebAPI.HTMLCanvasElement.asEventTarget === element->WebAPI.Element.asEventTarget)
  assert(canvas->WebAPI.HTMLCanvasElement.getAttribute("width") == Value("40"))
  assert(canvas->WebAPI.HTMLCanvasElement.getAttribute("height") == Value("20"))
  assert(canvas->WebAPI.HTMLCanvasElement.getAttribute("id") == Value("preview"))
  let context = canvas->WebAPI.HTMLCanvasElement.getContext2D(~options={alpha: false})
  assert(context != Null)
}
