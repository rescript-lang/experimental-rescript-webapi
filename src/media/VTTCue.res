type direction =
  | @as("") Horizontal
  | @as("rl") RightToLeft
  | @as("lr") LeftToRight

/** Both `line` and `position` accept a number or the native `"auto"` keyword. */
@unboxed
type lineAndPosition =
  | @as("auto") Auto
  | Number(float)

type lineAlign =
  | @as("start") Start
  | @as("center") Center
  | @as("end") End

type positionAlign =
  | @as("line-left") LineLeft
  | @as("center") Center
  | @as("line-right") LineRight
  | @as("auto") Auto

type align =
  | @as("start") Start
  | @as("center") Center
  | @as("end") End
  | @as("left") Left
  | @as("right") Right

/**
A native WebVTT cue. The timing, identifier and track fields come from `TextTrackCue`.
Check each optional property with `Option.isSome` before writing it. Assigning
`None` writes JavaScript `undefined`; it does not reliably reset a native property.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTCue)
*/
type t = {
  ...TextTrackCue.t,
  /**
  Check `cue.region->Option.isSome` before writing. Assign `Some(Value(region))`
  to attach a region or `Some(Null)` to clear it. `None` means unsupported.
  */
  mutable region?: Null.t<VTTRegion.t>,
  mutable vertical: direction,
  mutable snapToLines: bool,
  /** A line number when snapping to lines, otherwise a percentage, or `Auto`. */
  mutable line: lineAndPosition,
  /** `if cue.lineAlign->Option.isSome { cue.lineAlign = Some(End) }` */
  mutable lineAlign?: lineAlign,
  /** A percentage along the writing direction, or `Auto`. */
  mutable position: lineAndPosition,
  /** `if cue.positionAlign->Option.isSome { cue.positionAlign = Some(LineLeft) }` */
  mutable positionAlign?: positionAlign,
  /** Cue size as a percentage from 0 to 100. */
  mutable size: float,
  mutable align: align,
  mutable text: string,
}

include EventTarget.Impl({type t = t})

/**
Creates a cue with start and end times in seconds and a WebVTT text payload.

```res
let cue = WebAPI.VTTCue.make(0., 0.9, "Hello")
cue.text = "Updated cue"
```

[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTCue/VTTCue)
*/
@throws(JsExn) @new
external make: (float, float, string) => t = "VTTCue"

/** View the same native cue as a `TextTrackCue` for `TextTrack.addCue` and `removeCue`. */
external asTextTrackCue: t => TextTrackCue.t = "%identity"

/**
Narrows a track cue to a WebVTT cue in the current JavaScript realm. Returns `None`
for other cue types, foreign-realm cues, or when `VTTCue` is unavailable.
*/
let classify = (_cue: TextTrackCue.t): option<t> => {
  let matched: Null.t<t> = %raw(`typeof globalThis.VTTCue === "function"
    && _cue instanceof globalThis.VTTCue ? _cue : null`)
  matched->Null.toOption
}

/**
Parses the WebVTT text into a new document fragment.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/VTTCue/getCueAsHTML)
*/
@send
external getCueAsHTML: t => DocumentFragment.t = "getCueAsHTML"
