let fillStyle: CanvasTypes.fillStyle = %raw(`({foreign: true})`)
assert(%raw(`typeof globalThis.CanvasGradient !== "function"`))
assert(%raw(`typeof globalThis.CanvasPattern !== "function"`))
assert(%raw(`typeof globalThis.Document !== "function"`))
assert(%raw(`typeof globalThis.Element !== "function"`))
assert(FillStyle.toString(fillStyle) == None)
assert(FillStyle.toCanvasGradient(fillStyle) == None)
assert(FillStyle.toCanvasPattern(fillStyle) == None)
assert(FillStyle.decode(fillStyle) == None)

let root: IntersectionObserverTypes.root = %raw(`({foreign: true})`)
assert(IntersectionObserverRoot.toElement(root) == None)
assert(IntersectionObserverRoot.toDocument(root) == None)
assert(IntersectionObserverRoot.decode(root) == None)

assert(IntersectionObserverRoot.decode(IntersectionObserverRoot.fromNull) ==
  Some(IntersectionObserverRoot.Null))
