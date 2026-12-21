@val external fileStream: WebAPI.FileSystemWritableFileStream.t = "fileStream"

let _writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> =
  fileStream
  ->WebAPI.FileSystemWritableFileStream.asWritableStream
  ->WebAPI.WritableStream.getWriter
