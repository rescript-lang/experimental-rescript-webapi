let readable: WebAPI.ReadableStream.t<string> = WebAPI.ReadableStream.make()
let reader: WebAPI.FileTypes.readableStreamReader<string> =
  readable->WebAPI.ReadableStream.getReader

let writable: WebAPI.WritableStream.t<string> = WebAPI.WritableStream.make()
let writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> =
  writable->WebAPI.WritableStream.getWriter

@val external fileStreamForDirectWriter: WebAPI.FileSystemWritableFileStream.t =
  "fileStreamForDirectWriter"
@val external fileStreamForConvertedWriter: WebAPI.FileSystemWritableFileStream.t =
  "fileStreamForConvertedWriter"

let filesystemWriter = fileStreamForDirectWriter->WebAPI.FileSystemWritableFileStream.getWriter
let convertedWriter =
  fileStreamForConvertedWriter
  ->WebAPI.FileSystemWritableFileStream.asWritableStream
  ->WebAPI.WritableStream.getWriter
