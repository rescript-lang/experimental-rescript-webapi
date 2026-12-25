type shape = {...WebAPI.IntersectionObserverTypes.intersectionObserverEntry}

let fabricate = (record: shape) =>
  (record :> WebAPI.IntersectionObserverTypes.intersectionObserverEntry)
