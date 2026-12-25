// Set up the DOM without requiring the Window feature in the packed consumer.
@scope("document") @val
external createElement: string => WebAPI.DOMTree.element = "createElement"

@scope("document") @val
external body: WebAPI.DOMTree.element = "body"

let target = createElement("div")

target->WebAPI.Element.setAttribute(
  ~qualifiedName="style",
  ~value="position:fixed;top:0;left:0;width:40px;height:20px;border:2px solid",
)

let _ = body->WebAPI.Element.appendChild(target)

let intersections = Promise.make((resolve, _) => {
  let observer = WebAPI.IntersectionObserver.make(~callback=(entries, observer) => {
    observer->WebAPI.IntersectionObserver.disconnect
    resolve(entries)
  }, ~options={threshold: [0.5]})
  observer->WebAPI.IntersectionObserver.observe(target)
})

let resizes = Promise.make((resolve, _) => {
  let observer = WebAPI.ResizeObserver.make((entries, observer) => {
    observer->WebAPI.ResizeObserver.disconnect
    resolve(entries)
  })
  observer->WebAPI.ResizeObserver.observe(~target, ~options={box: BorderBox})
})

let mutations = Promise.make((resolve, _) => {
  let observer = WebAPI.MutationObserver.make((records, observer) => {
    observer->WebAPI.MutationObserver.disconnect
    resolve(records)
  })
  observer->WebAPI.MutationObserver.observe(
    ~target=target->WebAPI.Element.asNode,
    ~options={attributes: true, attributeOldValue: true, attributeFilter: ["data-state"]},
  )
  target->WebAPI.Element.setAttribute(~qualifiedName="data-state", ~value="ready")
})

let (entries, sizes, records) = await Promise.all3((intersections, resizes, mutations))
target->WebAPI.Element.remove

switch entries {
| [entry] =>
  assert(entry.target === target && entry.isIntersecting)
  assert(entry.intersectionRatio == 1.)
| _ => assert(false)
}

switch sizes {
| [entry] =>
  let resize: WebAPI.ResizeObserver.Types.resizeObserverEntry = entry
  assert(resize.target === target)
  switch (resize.contentBoxSize, resize.borderBoxSize) {
  | ([content], [border]) =>
    let size: WebAPI.ResizeObserver.Types.resizeObserverSize = content
    assert(size.inlineSize == 40. && size.blockSize == 20.)
    assert(border.inlineSize == 44. && border.blockSize == 24.)
  | _ => assert(false)
  }
| _ => assert(false)
}

switch records {
| [record] =>
  assert(record.target === target->WebAPI.Element.asNode)
  assert(record.type_ == "attributes" && record.attributeName == Value("data-state"))
  assert(record.oldValue == Null)
| _ => assert(false)
}
