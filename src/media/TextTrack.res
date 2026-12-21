type t = WebVttTypes.textTrack = {...WebVttTypes.textTrack}

include EventTarget.Impl({type t = t})

/**
Adds the given cue to textTrack's text track list of cues.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrack/addCue)
*/
@throws(JsExn) @send
external addCue: (t, TextTrackCue.t) => unit = "addCue"

/**
Removes the given cue from textTrack's text track list of cues.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrack/removeCue)
*/
@throws(JsExn) @send
external removeCue: (t, TextTrackCue.t) => unit = "removeCue"
