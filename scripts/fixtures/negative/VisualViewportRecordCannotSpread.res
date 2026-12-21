let copy = (viewport: WebAPI.VisualViewport.t): WebAPI.VisualViewport.t => {
  let backing: WebAPI.VisualViewportTypes.visualViewport = viewport
  let updated: WebAPI.VisualViewportTypes.visualViewport = {...backing, width: 800.}
  updated
}
