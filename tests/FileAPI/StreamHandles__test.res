let makeByteStream: unit => ReadableStream.t<
  Uint8Array.t,
> = %raw(`() => new ReadableStream({type: "bytes", pull(controller) {
    controller.enqueue(new Uint8Array([7]))
    controller.close()
  }})`)

let releaseReader = (_reader: FileTypes.readableStreamReader<Uint8Array.t>): unit =>
  %raw(`_reader.releaseLock()`)

let releaseWriter = (_writer: FileTypes.writableStreamDefaultWriter<string>): unit =>
  %raw(`_writer.releaseLock()`)

let isDefaultReader = (_reader: FileTypes.readableStreamReader<Uint8Array.t>): bool =>
  %raw(`_reader instanceof ReadableStreamDefaultReader`)

let isByobReader = (_reader: FileTypes.readableStreamReader<Uint8Array.t>): bool =>
  %raw(`_reader instanceof ReadableStreamBYOBReader`)

let readable = makeByteStream()
let defaultReader = readable->ReadableStream.getReader
assert(isDefaultReader(defaultReader))
assert(readable.locked)
releaseReader(defaultReader)
assert(!readable.locked)

let byobStream = makeByteStream()

let byobReader: FileTypes.readableStreamReader<Uint8Array.t> =
  byobStream->ReadableStream.getReader(~options={mode: Byob})

assert(isByobReader(byobReader))

assert(byobStream.locked)
releaseReader(byobReader)
assert(!byobStream.locked)

let writable: WritableStream.t<string> = WritableStream.make()
let writer = writable->WritableStream.getWriter
assert(writable.locked)
releaseWriter(writer)
assert(!writable.locked)
