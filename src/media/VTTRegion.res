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

/** Some browsers support `VTTCue` without exposing the `VTTRegion` constructor. */
let isSupported = (): bool => %raw(`typeof globalThis.VTTRegion === "function"`)

/**
Creates a native display region. Check `WebAPI.VTTRegion.isSupported()` before calling
`WebAPI.VTTRegion.make()` in browsers with partial WebVTT support.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTRegion/VTTRegion)
*/
@new
external make: unit => t = "VTTRegion"
