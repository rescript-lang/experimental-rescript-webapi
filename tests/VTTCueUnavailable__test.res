// This fixture runs in its own Node process, without browser constructors.
assert(%raw(`typeof globalThis.VTTCue === "undefined"`))
let otherCue: TextTrackCue.t = %raw(`({})`)
assert(otherCue->VTTCue.classify == None)
assert(!VTTRegion.isSupported())
