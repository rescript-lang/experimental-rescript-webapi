let _: WebAPI.MessageEvent.t<string> =
  WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict={data: "hello"})
