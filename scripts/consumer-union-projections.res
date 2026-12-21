let gradient: WebAPI.CanvasTypes.fillStyle => option<WebAPI.CanvasTypes.canvasGradient> =
  WebAPI.FillStyle.toCanvasGradient
let pattern: WebAPI.CanvasTypes.fillStyle => option<WebAPI.CanvasTypes.canvasPattern> =
  WebAPI.FillStyle.toCanvasPattern
let color: WebAPI.CanvasTypes.fillStyle => option<string> = WebAPI.FillStyle.toString
let element: WebAPI.IntersectionObserverTypes.root => option<WebAPI.DOMTree.element> =
  WebAPI.IntersectionObserverRoot.toElement
let document: WebAPI.IntersectionObserverTypes.root => option<WebAPI.DOM.document> =
  WebAPI.IntersectionObserverRoot.toDocument
let unsafeGradient: WebAPI.CanvasTypes.fillStyle => WebAPI.CanvasTypes.canvasGradient =
  WebAPI.FillStyle.unsafeToCanvasGradient
let unsafePattern: WebAPI.CanvasTypes.fillStyle => WebAPI.CanvasTypes.canvasPattern =
  WebAPI.FillStyle.unsafeToCanvasPattern
let unsafeColor: WebAPI.CanvasTypes.fillStyle => string = WebAPI.FillStyle.unsafeToString
let unsafeElement: WebAPI.IntersectionObserverTypes.root => WebAPI.DOMTree.element =
  WebAPI.IntersectionObserverRoot.unsafeToElement
let unsafeDocument: WebAPI.IntersectionObserverTypes.root => WebAPI.DOM.document =
  WebAPI.IntersectionObserverRoot.unsafeToDocument
