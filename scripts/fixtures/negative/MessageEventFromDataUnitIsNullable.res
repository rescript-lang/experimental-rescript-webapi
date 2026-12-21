let _: WebAPI.MessageEvent.t<unit> =
  WebAPI.MessageEvent.fromData(~type_="message", ~eventInitDict={data: ()})
