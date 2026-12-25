let fabricate = (
  entry: WebAPI.ResizeObserver.Types.resizeObserverEntry,
): WebAPI.ResizeObserver.Types.resizeObserverEntry => {
  target: entry.target,
  contentRect: entry.contentRect,
  borderBoxSize: [],
  contentBoxSize: [],
  devicePixelContentBoxSize: [],
}
