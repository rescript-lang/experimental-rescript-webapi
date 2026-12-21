@val external fileStream: WebAPI.FileSystemWritableFileStream.t = "fileStream"

let _writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> =
  fileStream->WebAPI.FileSystemWritableFileStream.getWriter
