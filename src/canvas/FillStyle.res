external fromString: string => CanvasTypes.fillStyle = "%identity"
external fromCanvasGradient: CanvasTypes.canvasGradient => CanvasTypes.fillStyle = "%identity"
external fromCanvasPattern: CanvasTypes.canvasPattern => CanvasTypes.fillStyle = "%identity"

let toString = (_t: CanvasTypes.fillStyle): option<string> =>
  %raw(`typeof _t === "string" ? _t : undefined`)

let toCanvasGradient = (_t: CanvasTypes.fillStyle): option<CanvasTypes.canvasGradient> =>
  %raw(`typeof globalThis.CanvasGradient === "function" && _t instanceof globalThis.CanvasGradient ? _t : undefined`)

let toCanvasPattern = (_t: CanvasTypes.fillStyle): option<CanvasTypes.canvasPattern> =>
  %raw(`typeof globalThis.CanvasPattern === "function" && _t instanceof globalThis.CanvasPattern ? _t : undefined`)

/**
Returns the fill style as a string without checking its runtime type. Use only when the caller
knows the style is a string; otherwise use `toString` and handle `None`.
 */
external unsafeToString: CanvasTypes.fillStyle => string = "%identity"

/**
Returns the fill style as a gradient without checking its runtime type. Use only when the caller
knows the style is a gradient; otherwise use `toCanvasGradient` and handle `None`.
 */
external unsafeToCanvasGradient: CanvasTypes.fillStyle => CanvasTypes.canvasGradient = "%identity"

/**
Returns the fill style as a pattern without checking its runtime type. Use only when the caller
knows the style is a pattern; otherwise use `toCanvasPattern` and handle `None`.
 */
external unsafeToCanvasPattern: CanvasTypes.fillStyle => CanvasTypes.canvasPattern = "%identity"

/**
Represents a decoded version of the abstract `fillStyle` type, used in Context2D.
 */
type decoded =
  | String(string)
  | CanvasGradient(CanvasTypes.canvasGradient)
  | CanvasPattern(CanvasTypes.canvasPattern)

let decode = (t: CanvasTypes.fillStyle): option<decoded> => {
  switch toCanvasGradient(t) {
  | Some(gradient) => Some(CanvasGradient(gradient))
  | None =>
    switch toCanvasPattern(t) {
    | Some(pattern) => Some(CanvasPattern(pattern))
    | None =>
      switch toString(t) {
      | Some(string) => Some(String(string))
      | None => None
      }
    }
  }
}
