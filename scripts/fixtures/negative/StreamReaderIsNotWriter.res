let stream: WebAPI.ReadableStream.t<string> = WebAPI.ReadableStream.make()
let _writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> = stream->WebAPI.ReadableStream.getReader
