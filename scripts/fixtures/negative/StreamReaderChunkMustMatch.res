let stream: WebAPI.ReadableStream.t<string> = WebAPI.ReadableStream.make()
let reader: WebAPI.FileTypes.readableStreamReader<string> = stream->WebAPI.ReadableStream.getReader
let _wrongChunk: WebAPI.FileTypes.readableStreamReader<int> = reader
