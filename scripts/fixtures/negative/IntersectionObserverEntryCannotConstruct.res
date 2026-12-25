let fabricate = (
  entry: WebAPI.IntersectionObserverTypes.intersectionObserverEntry,
): WebAPI.IntersectionObserverTypes.intersectionObserverEntry => {
  time: 0.,
  rootBounds: Null,
  boundingClientRect: entry.boundingClientRect,
  intersectionRect: entry.intersectionRect,
  isIntersecting: false,
  intersectionRatio: 0.,
  target: entry.target,
}
