let webVttOnly = (list: WebAPI.TextTrackCueList.t): array<WebAPI.VTTCue.t> =>
  list->WebAPI.TextTrackCueList.asArrayLike->Array.fromArrayLike
