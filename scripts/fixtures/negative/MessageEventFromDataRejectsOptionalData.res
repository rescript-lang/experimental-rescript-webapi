let optionalData: WebAPI.WebSocketsTypes.messageEventInit<string> = {}
let _ = WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict=optionalData)
