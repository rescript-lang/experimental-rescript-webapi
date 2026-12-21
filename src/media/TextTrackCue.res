/**
Common timing and track properties of a native cue. Create a concrete cue with
`WebAPI.VTTCue.make` and use `WebAPI.VTTCue.asTextTrackCue` to pass it to a track.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackCue)
*/
type t = WebVttTypes.textTrackCue = {...WebVttTypes.textTrackCue}

include EventTarget.Impl({type t = t})
