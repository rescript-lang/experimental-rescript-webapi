external fromDocument: DOM.document => IntersectionObserverTypes.root = "%identity"
external fromElement: DOMTree.element => IntersectionObserverTypes.root = "%identity"
external fromNull: IntersectionObserverTypes.root = "null"

let isDocument = (_: 't): bool =>
  %raw(`typeof globalThis.Document === "function" && param instanceof globalThis.Document`)

let toElement = (_t: IntersectionObserverTypes.root): option<DOMTree.element> =>
  %raw(`typeof globalThis.Element === "function" && _t instanceof globalThis.Element ? _t : undefined`)

let toDocument = (_t: IntersectionObserverTypes.root): option<DOM.document> =>
  %raw(`typeof globalThis.Document === "function" && _t instanceof globalThis.Document ? _t : undefined`)

/**
Returns the root as a document without checking its runtime type. Use only when the caller knows
the root is a document; otherwise use `toDocument` and handle `None`.
 */
external unsafeToDocument: IntersectionObserverTypes.root => DOM.document = "%identity"

/**
Returns the root as an element without checking its runtime type. Use only when the caller knows
the root is an element; otherwise use `toElement` and handle `None`.
 */
external unsafeToElement: IntersectionObserverTypes.root => DOMTree.element = "%identity"

type decoded =
  | Element(DOMTree.element)
  | Document(DOM.document)
  | Null

let decode = (t: IntersectionObserverTypes.root): option<decoded> => {
  switch toElement(t) {
  | Some(element) => Some(Element(element))
  | None if isDocument(t) =>
    switch toDocument(t) {
    | Some(document) => Some(Document(document))
    | None => None
    }
  | None =>
    if t == fromNull {
      Some(Null)
    } else {
      None
    }
  }
}
