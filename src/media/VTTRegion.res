type scroll =
  | @as("") NoScroll
  | @as("up") Up

/**
A WebVTT cue display region. Width and anchor coordinates are percentages.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTRegion)
*/
type t = {
  mutable id: string,
  mutable width: float,
  mutable lines: int,
  mutable regionAnchorX: float,
  mutable regionAnchorY: float,
  mutable viewportAnchorX: float,
  mutable viewportAnchorY: float,
  mutable scroll: scroll,
}

/**
Checks for the native constructor. Check `cue.region->Option.isSome` separately
before assigning a region to a cue.
*/
let isSupported = (): bool => %raw(`typeof globalThis.VTTRegion === "function"`)

/**
Creates a native display region.

```res
let assignRegion = (cue: WebAPI.VTTCue.t) => {
  if cue.region->Option.isSome && WebAPI.VTTRegion.isSupported() {
    let region = WebAPI.VTTRegion.make()
    region.scroll = Up
    cue.region = Some(Value(region))
  }
}
```

To clear a supported `region` property, assign `Some(Null)` rather than `None`.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTRegion/VTTRegion)
*/
@new
external make: unit => t = "VTTRegion"
