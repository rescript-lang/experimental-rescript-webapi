let _: WebAPI.MessageEvent.t<option<string>> =
  WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict={data: None})
