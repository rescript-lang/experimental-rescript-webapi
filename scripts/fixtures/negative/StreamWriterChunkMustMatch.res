let stream: WebAPI.WritableStream.t<string> = WebAPI.WritableStream.make()
let writer: WebAPI.FileTypes.writableStreamDefaultWriter<string> = stream->WebAPI.WritableStream.getWriter
let _wrongChunk: WebAPI.FileTypes.writableStreamDefaultWriter<int> = writer
