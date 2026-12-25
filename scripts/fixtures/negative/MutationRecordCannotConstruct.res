let fabricate = (
  record: WebAPI.MutationObserver.mutationRecord,
): WebAPI.MutationObserver.mutationRecord => {
  type_: "childList",
  target: record.target,
  addedNodes: record.addedNodes,
  removedNodes: record.removedNodes,
  previousSibling: Null,
  nextSibling: Null,
  attributeName: Null,
  attributeNamespace: Null,
  oldValue: Null,
}
