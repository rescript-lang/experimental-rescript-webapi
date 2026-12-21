/**
A caller-owned callback dictionary for DOM tree traversal. The callback returns
1 to accept, 2 to reject, or 3 to skip a node. Construct a value directly and
pass it to Document.createTreeWalker or Document.createNodeIterator.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/NodeFilter)
*/
type t = {
  acceptNode: DOMTree.node => int,
}

@send
external acceptNode: (t, DOMTree.node) => int = "acceptNode"
