let maybeViewport: Null.t<WebAPI.VisualViewport.t> = WebAPI.DOM.window->WebAPI.Window.visualViewport
assert(maybeViewport === WebAPI.DomGlobal.visualViewport)

switch maybeViewport {
| Null => assert(false) // The active Chromium page has a visual viewport.
| Value(viewport) =>
  assert(viewport.width > 0. && viewport.height > 0. && viewport.scale > 0.)

  let target: WebAPI.DOM.eventTarget = viewport->WebAPI.VisualViewport.asEventTarget
  let event = WebAPI.Event.make(~type_="viewport-check")
  assert(viewport->WebAPI.VisualViewport.dispatchEvent(event))
  assert(event->WebAPI.Event.target === Value(target))
}
