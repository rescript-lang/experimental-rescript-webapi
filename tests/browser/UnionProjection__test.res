let context = %raw(`document.createElement("canvas").getContext("2d")`)

let gradient =
  context->CanvasRenderingContext2D.createLinearGradient(~x0=0., ~y0=0., ~x1=4., ~y1=4.)

let gradientStyle = FillStyle.fromCanvasGradient(gradient)
assert(FillStyle.toCanvasGradient(gradientStyle) == Some(gradient))
assert(FillStyle.toCanvasPattern(gradientStyle) == None)
assert(FillStyle.toString(gradientStyle) == None)
assert(FillStyle.unsafeToCanvasGradient(gradientStyle) == gradient)
assert(FillStyle.decode(gradientStyle) == Some(FillStyle.CanvasGradient(gradient)))

let patternCanvas = %raw(`document.createElement("canvas")`)

let pattern =
  context
  ->CanvasRenderingContext2D.createPattern(~image=patternCanvas, ~repetition="repeat")
  ->Null.getUnsafe

let patternStyle = FillStyle.fromCanvasPattern(pattern)
assert(FillStyle.toCanvasPattern(patternStyle) == Some(pattern))
assert(FillStyle.toCanvasGradient(patternStyle) == None)
assert(FillStyle.toString(patternStyle) == None)
assert(FillStyle.decode(patternStyle) == Some(FillStyle.CanvasPattern(pattern)))
assert(FillStyle.unsafeToCanvasPattern(patternStyle) == pattern)

let stringStyle = FillStyle.fromString("teal")
assert(FillStyle.toString(stringStyle) == Some("teal"))
assert(FillStyle.toCanvasGradient(stringStyle) == None)
assert(FillStyle.toCanvasPattern(stringStyle) == None)
assert(FillStyle.decode(stringStyle) == Some(FillStyle.String("teal")))
assert(FillStyle.unsafeToString(stringStyle) == "teal")

let element = DomGlobal.document->Document.createElement("div")
let elementRoot = IntersectionObserverRoot.fromElement(element)
assert(IntersectionObserverRoot.toElement(elementRoot) == Some(element))
assert(IntersectionObserverRoot.toDocument(elementRoot) == None)
assert(IntersectionObserverRoot.unsafeToElement(elementRoot) == element)

assert(IntersectionObserverRoot.decode(elementRoot) ==
  Some(IntersectionObserverRoot.Element(element)))

let documentRoot = IntersectionObserverRoot.fromDocument(DomGlobal.document)
assert(IntersectionObserverRoot.toDocument(documentRoot) == Some(DomGlobal.document))
assert(IntersectionObserverRoot.toElement(documentRoot) == None)
assert(IntersectionObserverRoot.unsafeToDocument(documentRoot) == DomGlobal.document)

assert(IntersectionObserverRoot.decode(documentRoot) ==
  Some(IntersectionObserverRoot.Document(DomGlobal.document)))

assert(IntersectionObserverRoot.decode(IntersectionObserverRoot.fromNull) ==
  Some(IntersectionObserverRoot.Null))

let foreignValues = %raw(`(() => {
  const frame = document.createElement("iframe");
  document.body.append(frame);
  const foreignDocument = frame.contentDocument;
  const foreignElement = foreignDocument.createElement("div");
  const foreignCanvas = foreignDocument.createElement("canvas");
  const foreignGradient = foreignCanvas.getContext("2d").createLinearGradient(0, 0, 1, 1);
  frame.remove();
  return {foreignDocument, foreignElement, foreignGradient};
})()`)

let foreignGradient: CanvasTypes.fillStyle = %raw(`foreignValues.foreignGradient`)
assert(FillStyle.decode(foreignGradient) == None)
let foreignElement: IntersectionObserverTypes.root = %raw(`foreignValues.foreignElement`)
let foreignDocument: IntersectionObserverTypes.root = %raw(`foreignValues.foreignDocument`)
assert(IntersectionObserverRoot.decode(foreignElement) == None)
assert(IntersectionObserverRoot.decode(foreignDocument) == None)
