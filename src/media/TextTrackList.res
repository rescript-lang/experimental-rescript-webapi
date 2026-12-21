/**
[See TextTrackList on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackList)
*/
type t = private {
  /**
    [Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackList/length)
    */
  length: int,
}

include EventTarget.Impl({type t = t})

/**
Views the live track list without copying it. Use `Array.fromArrayLike` to
snapshot the current membership while keeping the same native track objects.

```res
let tracksSnapshot = (video: WebAPI.HTMLVideoElement.t) =>
  video.textTracks->WebAPI.TextTrackList.asArrayLike->Array.fromArrayLike
```

[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackList)
*/
external asArrayLike: t => Array.arrayLike<TextTrack.t> = "%identity"

/**
Reads `list[index]` directly. Returns `None` for an out-of-bounds index.
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackList)
*/
@get_index
external get: (t, int) => option<TextTrack.t> = ""

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/TextTrackList/getTrackById)
*/
@send
external getTrackById: (t, string) => Null.t<TextTrack.t> = "getTrackById"
