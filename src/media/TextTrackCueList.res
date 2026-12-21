type t = WebVttTypes.textTrackCueList = private {...WebVttTypes.textTrackCueList}

/**
Views the live list without copying it. `Array.fromArrayLike` snapshots the list's
membership, not the cue objects. Use `WebAPI.VTTCue.classify` for WebVTT-specific fields.

```res
let snapshot = list->WebAPI.TextTrackCueList.asArrayLike->Array.fromArrayLike
```

[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackCueList)
*/
external asArrayLike: t => Array.arrayLike<TextTrackCue.t> = "%identity"

/**
Reads `list[index]` without copying the list. Returns `None` for an out-of-bounds index.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackCueList)
*/
@get_index
external get: (t, int) => option<TextTrackCue.t> = ""

/**
Returns the first text track cue (in text track cue order) with text track cue identifier id.

Returns null if none of the cues have the given identifier or if the argument is the empty string.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackCueList/getCueById)
*/
@send
external getCueById: (t, string) => Null.t<TextTrackCue.t> = "getCueById"
