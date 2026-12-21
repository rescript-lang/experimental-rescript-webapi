let addCaption = (video: WebAPI.HTMLVideoElement.t) => {
  let track: WebAPI.TextTrack.t = video->WebAPI.HTMLVideoElement.addTextTrack(~kind=Captions)
  track.mode = Hidden
  let cue = WebAPI.VTTCue.make(0., 0.9, "Hello")
  cue.text = "Updated"
  cue.position = Number(50.)
  cue.line = Auto
  if cue.lineAlign->Option.isSome {
    cue.lineAlign = Some(End)
  }
  if cue.positionAlign->Option.isSome {
    cue.positionAlign = Some(LineLeft)
  }
  if cue.region->Option.isSome && WebAPI.VTTRegion.isSupported() {
    let region = WebAPI.VTTRegion.make()
    region.scroll = Up
    cue.region = Some(Value(region))
  }
  let fragment: WebAPI.DocumentFragment.t = cue->WebAPI.VTTCue.getCueAsHTML
  let base: WebAPI.TextTrackCue.t = cue->WebAPI.VTTCue.asTextTrackCue
  track->WebAPI.TextTrack.addCue(base)
  track->WebAPI.TextTrack.removeCue(base)
  fragment
}

let readTracks = (video: WebAPI.HTMLVideoElement.t) => {
  let live: Array.arrayLike<WebAPI.TextTrack.t> = video.textTracks->WebAPI.TextTrackList.asArrayLike
  let first: option<WebAPI.TextTrack.t> = video.textTracks->WebAPI.TextTrackList.get(0)
  (live->Array.fromArrayLike, first)
}

let readCues = (list: WebAPI.TextTrackCueList.t) => {
  let snapshot: array<WebAPI.TextTrackCue.t> =
    list->WebAPI.TextTrackCueList.asArrayLike->Array.fromArrayLike
  let first: option<WebAPI.TextTrackCue.t> = list->WebAPI.TextTrackCueList.get(0)
  let byId: Null.t<WebAPI.TextTrackCue.t> = list->WebAPI.TextTrackCueList.getCueById("intro")
  (snapshot, first, byId)
}
