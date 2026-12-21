let requestAsString = (navigator: WebAPI.Navigator.t) => {
  let result: promise<string> = WebAPI.Navigator.requestMediaKeySystemAccess(
    navigator,
    ~keySystem="example",
    ~supportedConfigurations=[],
  )
  result
}
