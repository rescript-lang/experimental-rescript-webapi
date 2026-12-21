let canvas = OffscreenCanvas.make(~width=8, ~height=8)

switch OffscreenCanvas.getContext2D(canvas) {
| Null => assert(false)
| Value(context) =>
  assert(context.canvas.width == 8)
  assert(context.canvas.height == 8)
  context.globalAlpha = 0.5
  assert(context.globalAlpha == 0.5)
}
