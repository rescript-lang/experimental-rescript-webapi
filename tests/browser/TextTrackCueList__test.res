let video: HTMLVideoElement.t = %raw(`document.createElement("video")`)
let tracks = video.textTracks
let liveTracks = tracks->TextTrackList.asArrayLike
assert(tracks->TextTrackList.get(0) == None)
assert(liveTracks->Array.fromArrayLike->Array.length == 0)

let track = video->HTMLVideoElement.addTextTrack(~kind=Subtitles)
let trackSnapshot = liveTracks->Array.fromArrayLike
let second = video->HTMLVideoElement.addTextTrack(~kind=Captions)
assert(trackSnapshot->Array.length == 1 && trackSnapshot[0] === Some(track))
assert(tracks.length == 2 && liveTracks->Array.fromArrayLike->Array.length == 2)
assert(tracks->TextTrackList.get(0) === Some(track))
assert(tracks->TextTrackList.get(1) === Some(second))
assert(tracks->TextTrackList.get(-1) == None && tracks->TextTrackList.get(2) == None)
assert(tracks->TextTrackList.getTrackById("missing") == Null)

track.mode = Disabled
assert(track.cues == Null && track.activeCues == Null)
track.mode = Hidden

switch tracks->TextTrackList.get(0)->Option.flatMap(track => track.cues->Null.toOption) {
| None => assert(false)
| Some(list) =>
  let live = list->TextTrackCueList.asArrayLike
  assert(list.length == 0 && live->Array.fromArrayLike->Array.length == 0)
  assert(list->TextTrackCueList.get(0) == None)

  let later = VTTCue.make(3., 4., "Second")->VTTCue.asTextTrackCue
  let earlier = VTTCue.make(1., 2., "First")->VTTCue.asTextTrackCue
  earlier.id = "first"
  track->TextTrack.addCue(later)
  track->TextTrack.addCue(earlier)

  let snapshot = live->Array.fromArrayLike
  assert(list.length == 2 && snapshot->Array.length == 2)
  assert(snapshot[0] === Some(earlier) && snapshot[1] === Some(later))
  assert(list->TextTrackCueList.get(0) === Some(earlier))
  assert(list->TextTrackCueList.get(-1) == None && list->TextTrackCueList.get(2) == None)
  assert(list->TextTrackCueList.getCueById("first") === Value(earlier))
  assert(list->TextTrackCueList.getCueById("") == Null)
  assert(list->TextTrackCueList.getCueById("missing") == Null)

  track->TextTrack.removeCue(earlier)
  assert(list.length == 1 && list->TextTrackCueList.get(0) === Some(later))
  assert(live->Array.fromArrayLike->Array.length == 1)
  assert(list->TextTrackCueList.getCueById("first") == Null)
  earlier.id = "changed"
  assert(snapshot->Array.length == 2)
  switch snapshot[0] {
  | Some(cue) =>
    assert(cue.id == "changed")
    assert(cue->VTTCue.classify->Option.map(cue => cue.text) == Some("First"))
  | None => assert(false)
  }
  track->TextTrack.removeCue(later)
  assert(live->Array.fromArrayLike->Array.length == 0)
}
