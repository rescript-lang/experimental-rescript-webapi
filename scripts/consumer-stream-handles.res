let readable: WebAPI.ReadableStream.t<string> = WebAPI.ReadableStream.make()
let reader: WebAPI.FileTypes.readableStreamReader<string> =
  readable->WebAPI.ReadableStream.getReader

let writable: WebAPI.WritableStream.t<string> = WebAPI.WritableStream.make()
let writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> =
  writable->WebAPI.WritableStream.getWriter

let checkFileSystemWriter = (fileStream: WebAPI.FileSystemWritableFileStream.t) => {
  let filesystemWriter: WebAPI.FileTypes.writableStreamDefaultWriter<unknown> =
    fileStream->WebAPI.FileSystemWritableFileStream.getWriter
  let convertedWriter: WebAPI.FileTypes.writableStreamDefaultWriter<unknown> =
    fileStream
    ->WebAPI.FileSystemWritableFileStream.asWritableStream
    ->WebAPI.WritableStream.getWriter
  (filesystemWriter, convertedWriter)
}
