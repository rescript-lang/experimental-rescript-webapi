let video: HTMLVideoElement.t = %raw(`document.createElement("video")`)
let track = video->HTMLVideoElement.addTextTrack(~kind=Captions, ~label="Captions", ~language="en")
track.mode = Hidden

let cue = VTTCue.make(0., 0.9, "Hello")
let base = cue->VTTCue.asTextTrackCue
assert(base.track == Null)
assert(base.startTime == 0. && base.endTime == 0.9)
assert(cue.text == "Hello")
base.id = "intro"
cue.endTime = 2.
cue.pauseOnExit = true
assert(cue.id == "intro" && base.endTime == 2. && base.pauseOnExit)

assert(cue.vertical == Horizontal && cue.snapToLines)
assert(cue.line == Auto && cue.position == Auto)
cue.vertical = RightToLeft
cue.snapToLines = false
cue.line = Number(25.)
cue.position = Number(40.)
cue.size = 60.
cue.align = Start
assert(cue.vertical == RightToLeft && !cue.snapToLines)
assert(cue.line == Number(25.) && cue.position == Number(40.))
assert(cue.size == 60. && cue.align == Start)
cue.line = Auto
cue.position = Auto
assert(cue.line == Auto && cue.position == Auto)

// Don't create expando properties on browsers without these WebVTT features.
if cue.lineAlign->Option.isSome {
  cue.lineAlign = Some(End)
  assert(cue.lineAlign == Some(End))
}

if cue.positionAlign->Option.isSome {
  cue.positionAlign = Some(LineRight)
  assert(cue.positionAlign == Some(LineRight))
}

if VTTRegion.isSupported() {
  let region = VTTRegion.make()
  assert(region.scroll == NoScroll)
  region.id = "captions"
  region.width = 70.
  region.lines = 4
  region.regionAnchorX = 5.
  region.regionAnchorY = 90.
  region.viewportAnchorX = 15.
  region.viewportAnchorY = 85.
  region.scroll = Up
  assert(region.id == "captions" && region.width == 70. && region.lines == 4)
  assert(region.regionAnchorX == 5. && region.regionAnchorY == 90.)
  assert(region.viewportAnchorX == 15. && region.viewportAnchorY == 85.)
  assert(region.scroll == Up)

  if cue.region->Option.isSome {
    assert(cue.region == Some(Null))
    cue.region = Some(Value(region))
    assert(cue.region === Some(Value(region)))
    cue.region = Some(Null)
    assert(cue.region == Some(Null))
  }
}

let entered = ref(false)
let onEnter = (_event: DOM.event) => entered := true
base->TextTrackCue.addEventListener(Custom("enter"), onEnter)
assert(cue->VTTCue.dispatchEvent(Event.make(~type_="enter")))
assert(entered.contents)
base->TextTrackCue.removeEventListener(Custom("enter"), onEnter)

track->TextTrack.addCue(base)
assert(cue.track === Value(track))

switch base->VTTCue.classify {
| Some(narrowed) =>
  assert(narrowed === cue)
  narrowed.text = "<b>Updated</b>"
  let fragment = narrowed->VTTCue.getCueAsHTML
  assert(fragment.textContent == Value("Updated"))
  assert(fragment->DocumentFragment.querySelector("b")->Null.toOption->Option.isSome)
| None => assert(false)
}

assert(cue.text == "<b>Updated</b>")
track->TextTrack.removeCue(base)
assert(base.track == Null)

// A real cue from another realm does not pass the local constructor check.
let foreignCue: TextTrackCue.t = %raw(`(() => {
  const frame = document.createElement("iframe");
  document.body.append(frame);
  try {
    return new frame.contentWindow.VTTCue(0, 1, "Other realm");
  } finally {
    frame.remove();
  }
})()`)

assert(foreignCue->VTTCue.classify == None)
