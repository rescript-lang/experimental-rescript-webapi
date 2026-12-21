@scope("globalThis")
external document: DOM.document = "document"

let root = Document.createElement(document, "div")
let keep = Document.createElement(document, "span")
let skipParent = Document.createElement(document, "div")
let skipChild = Document.createElement(document, "span")
let rejectParent = Document.createElement(document, "div")
let rejectChild = Document.createElement(document, "span")
let _ = %raw(`(() => { skipParent.id = "skip"; rejectParent.id = "reject"; root.append(keep, skipParent, rejectParent); skipParent.append(skipChild); rejectParent.append(rejectChild); document.body.append(root); })()`)
let calls = ref(0)

let filter: NodeFilter.t = {
  acceptNode: _node => {
    calls := calls.contents + 1
    if %raw(`_node.id === "reject"`) {
      2
    } else if %raw(`_node.id === "skip"`) {
      3
    } else {
      1
    }
  },
}

let walker = Document.createTreeWalker(document, ~root=root :> DOMTree.node, ~filter)
let walkerFirst = TreeWalker.nextNode(walker)
let walkerSecond = TreeWalker.nextNode(walker)
let walkerThird = TreeWalker.nextNode(walker)
assert(%raw(`walkerFirst === keep`))
assert(%raw(`walkerSecond === skipChild`))
assert(%raw(`walkerThird === null`))
assert(calls.contents > 0)
let iterator = Document.createNodeIterator(document, ~root=root :> DOMTree.node, ~filter)
let first = NodeIterator.nextNode(iterator)
assert(%raw(`first === root`))
let iteratorSecond = NodeIterator.nextNode(iterator)
let iteratorThird = NodeIterator.nextNode(iterator)
let iteratorFourth = NodeIterator.nextNode(iterator)
let iteratorFifth = NodeIterator.nextNode(iterator)
assert(%raw(`iteratorSecond === keep`))
assert(%raw(`iteratorThird === skipChild`))
assert(%raw(`iteratorFourth === rejectChild`))
assert(%raw(`iteratorFifth === null`))
%raw(`root.remove()`)

let defaultEvent = MessageEvent.make(~type_="message")
assert(%raw(`defaultEvent.data === null`))
let emptyInitEvent = MessageEvent.make(~type_="message", ~eventInitDict={})
assert(%raw(`emptyInitEvent.data === null`))
let metadataOnly = MessageEvent.make(~type_="message", ~eventInitDict={origin: "test"})
assert(%raw(`metadataOnly.data === null && metadataOnly.origin === "test"`))
let payload = %raw(`({answer: 42})`)
let supplied = MessageEvent.fromData(~type_="message", ~eventInitDict={data: payload})
assert(%raw(`supplied.data === payload`))
let suppliedString = MessageEvent.fromData(~type_="message", ~eventInitDict={data: "hello"})
assert(%raw(`suppliedString.data === "hello"`))
let explicitNull = MessageEvent.fromData(~type_="message", ~eventInitDict={data: Null.null})
assert(%raw(`explicitNull.data === null`))
let absentOption = MessageEvent.fromData(~type_="message", ~eventInitDict={data: None})
assert(%raw(`absentOption.data === null`))
let unitData = MessageEvent.fromData(~type_="message", ~eventInitDict={data: ()})
assert(%raw(`unitData.data === null`))

let undefinedData = MessageEvent.fromData(
  ~type_="message",
  ~eventInitDict={data: %raw(`undefined`)},
)

assert(%raw(`undefinedData.data === null`))
